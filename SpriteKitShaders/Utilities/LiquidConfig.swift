//
//  LiquidConfig.swift
//  SpriteKitShaders
//

import CoreGraphics
import Foundation

#if canImport(AppKit)
import AppKit
#endif

/// Centralized inspector parameters for the LiquidSimulate particle-fluid demo.
struct LiquidConfig: Equatable {
    // MARK: - Fill levels (0...1) — mapped to particle counts

    var leftFillLevel: CGFloat
    var rightFillLevel: CGFloat

    // MARK: - Surface disturbance (WaterJoint-inspired)

    /// Impulse scale applied to particles when the cup accelerates.
    var waveAmplitude: CGFloat
    /// How quickly disturbance oscillates / decays (higher = snappier ripples).
    var waveFrequency: CGFloat

    // MARK: - Appearance (LiquidKit metaball)

    var colorRed: CGFloat
    var colorGreen: CGFloat
    var colorBlue: CGFloat
    /// Liquid opacity after threshold (0...1).
    var transparency: CGFloat
    /// Specular / bright-edge boost on the metaball threshold band.
    var highlightStrength: CGFloat
    /// Gaussian blur radius for metaball fusion (LiquidKit-style).
    var blurRadius: CGFloat

    // MARK: - Dynamics

    /// Maps to particle linear damping (higher = thicker).
    var viscosity: CGFloat
    /// Absolute tilt (radians) before the cup rim lid opens and fluid can spill.
    var overflowThreshold: CGFloat
    /// Extra ejection impulse scale when particles leave the rim.
    var pourSpeed: CGFloat
    /// Hint distance for aligning pour toward the peer cup (soft guidance).
    var pourProximity: CGFloat

    // MARK: - Particle budget

    /// Particles that represent a completely full cup.
    var maxParticlesPerCup: Int
    /// Circle radius of each fluid bead.
    var particleRadius: CGFloat

    // MARK: - Defaults

    static let `default` = LiquidConfig(
        leftFillLevel: 0,
        rightFillLevel: 0.5,
        waveAmplitude: 0.35,
        waveFrequency: 8,
        colorRed: 0.22,
        colorGreen: 0.55,
        colorBlue: 0.92,
        transparency: 0.82,
        highlightStrength: 0.45,
        blurRadius: 22,
        viscosity: 2.4,
        overflowThreshold: 0.55,
        pourSpeed: 0.55,
        pourProximity: 240,
        maxParticlesPerCup: 36,
        particleRadius: 9
    )

#if canImport(AppKit)
    var waterNSColor: NSColor {
        get {
            NSColor(
                calibratedRed: colorRed,
                green: colorGreen,
                blue: colorBlue,
                alpha: 1
            )
        }
        set {
            let converted = newValue.usingColorSpace(.genericRGB) ?? newValue
            var r: CGFloat = 0
            var g: CGFloat = 0
            var b: CGFloat = 0
            var a: CGFloat = 0
            converted.getRed(&r, green: &g, blue: &b, alpha: &a)
            colorRed = r
            colorGreen = g
            colorBlue = b
        }
    }
#endif
}

/// Pure helpers for particle-fluid mapping (no `SKNode` dependency).
enum LiquidPhysics {
    static func clampedFill(_ value: CGFloat) -> CGFloat {
        min(1, max(0, value))
    }

    /// Converts a fill fraction to a particle count.
    static func particleCount(fillLevel: CGFloat, maxParticles: Int) -> Int {
        let maxCount = max(0, maxParticles)
        guard maxCount > 0 else { return 0 }
        return Int((clampedFill(fillLevel) * CGFloat(maxCount)).rounded())
    }

    /// Converts a particle count back to a fill fraction.
    static func fillLevel(particleCount: Int, maxParticles: Int) -> CGFloat {
        let maxCount = max(1, maxParticles)
        return clampedFill(CGFloat(max(0, particleCount)) / CGFloat(maxCount))
    }

    /// Linear damping from viscosity (LiquidKit particles used low restitution + mass).
    static func linearDamping(viscosity: CGFloat) -> CGFloat {
        min(8, max(0.05, viscosity * 0.85))
    }

    /// Restitution shrinks as viscosity rises (thicker liquid is less bouncy).
    static func restitution(viscosity: CGFloat) -> CGFloat {
        let t = min(1, max(0, (viscosity - 0.4) / 7.6))
        return 0.28 * (1 - t) + 0.02 * t
    }

    /// Whether the rim lid should stay closed for the current tilt.
    static func isLidClosed(tiltRadians: CGFloat, overflowThreshold: CGFloat) -> Bool {
        abs(tiltRadians) <= max(0.05, overflowThreshold)
    }

    /// Soft pour guidance: unit vector from source toward target when in range and tipping that way.
    static func pourGuidance(
        from sourcePosition: CGPoint,
        sourceTilt: CGFloat,
        to targetPosition: CGPoint,
        proximity: CGFloat
    ) -> CGVector? {
        let dx = targetPosition.x - sourcePosition.x
        let dy = targetPosition.y - sourcePosition.y
        let distance = (dx * dx + dy * dy).squareRoot()
        guard distance <= proximity, distance > 0.001 else { return nil }

        let tipDirection: CGFloat = sourceTilt < 0 ? 1 : (sourceTilt > 0 ? -1 : 0)
        guard tipDirection != 0 else { return nil }
        let towardTarget: CGFloat = dx >= 0 ? 1 : -1
        guard tipDirection == towardTarget else { return nil }

        return CGVector(dx: dx / distance, dy: dy / distance)
    }

    /// Disturbance impulse magnitude from cup acceleration (wave amp/freq).
    static func disturbanceImpulse(
        acceleration: CGFloat,
        waveAmplitude: CGFloat,
        waveFrequency: CGFloat,
        deltaTime: CGFloat
    ) -> CGFloat {
        let accel = abs(acceleration)
        guard accel > 80 else { return 0 }
        let freq = max(0.5, waveFrequency)
        let pulse = 0.5 + 0.5 * sin(accel * 0.01 * freq)
        return waveAmplitude * min(1.5, accel / 1200) * pulse * max(0, deltaTime) * 60
    }

    /// Grid spawn positions inside a cup’s local interior (bottom-up fill).
    static func spawnPositions(
        count: Int,
        innerWidth: CGFloat,
        innerHeight: CGFloat,
        particleRadius: CGFloat
    ) -> [CGPoint] {
        guard count > 0 else { return [] }
        let spacing = max(particleRadius * 1.65, 4)
        let usableWidth = max(spacing, innerWidth - particleRadius * 2)
        let cols = max(1, Int(usableWidth / spacing))
        var points: [CGPoint] = []
        points.reserveCapacity(count)

        var row = 0
        while points.count < count {
            let y = -innerHeight * 0.5 + particleRadius + CGFloat(row) * spacing
            if y > innerHeight * 0.45 { break }
            let rowOffset = row.isMultiple(of: 2) ? 0 : spacing * 0.5
            for col in 0..<cols {
                if points.count >= count { break }
                let x = -usableWidth * 0.5 + rowOffset + CGFloat(col) * spacing
                if abs(x) > usableWidth * 0.5 + particleRadius { continue }
                points.append(CGPoint(x: x, y: y))
            }
            row += 1
            if row > 64 { break }
        }
        return points
    }
}
