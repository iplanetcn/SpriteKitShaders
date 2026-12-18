//
//  LiquidConfig.swift
//  SpriteKitShaders
//

import CoreGraphics
import Foundation

#if canImport(AppKit)
import AppKit
#endif

/// Centralized inspector parameters for the LiquidSimulate demo.
struct LiquidConfig: Equatable {
    // MARK: - Fill levels (0...1)

    /// Left cup fill fraction.
    var leftFillLevel: CGFloat
    /// Right cup fill fraction.
    var rightFillLevel: CGFloat

    // MARK: - Surface wave (shader)

    /// Horizontal/vertical wave displacement amplitude in UV space.
    var waveAmplitude: CGFloat
    /// Wave spatial frequency along the surface.
    var waveFrequency: CGFloat

    // MARK: - Appearance

    /// Red channel of the water tint (0...1).
    var colorRed: CGFloat
    /// Green channel of the water tint (0...1).
    var colorGreen: CGFloat
    /// Blue channel of the water tint (0...1).
    var colorBlue: CGFloat
    /// Base water opacity (0...1).
    var transparency: CGFloat
    /// Specular highlight strength on the surface band.
    var highlightStrength: CGFloat

    // MARK: - Dynamics

    /// Damping of surface slosh velocity (higher = settles faster / “thicker”).
    var viscosity: CGFloat
    /// Absolute tilt (radians) at which water begins to spill.
    var overflowThreshold: CGFloat
    /// Base fill transferred per second when spilling at full tip.
    var pourSpeed: CGFloat
    /// Max distance between cup centers for a continuous pour into the peer.
    var pourProximity: CGFloat

    // MARK: - Defaults

    static let `default` = LiquidConfig(
        leftFillLevel: 0,
        rightFillLevel: 0.5,
        waveAmplitude: 0.018,
        waveFrequency: 10,
        colorRed: 0.22,
        colorGreen: 0.55,
        colorBlue: 0.92,
        transparency: 0.78,
        highlightStrength: 0.55,
        viscosity: 2.8,
        overflowThreshold: 0.45,
        pourSpeed: 0.35,
        pourProximity: 220
    )

    // MARK: - Derived

    /// Water tint as `CGColor` components for shader uniforms.
    var waterColorComponents: (r: CGFloat, g: CGFloat, b: CGFloat) {
        (colorRed, colorGreen, colorBlue)
    }

#if canImport(AppKit)
    /// SwiftUI / AppKit color bridge for the inspector color picker.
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

/// Pure helpers for cup liquid dynamics (no `SKNode` dependency).
enum LiquidPhysics {
    /// Integrates surface slosh using horizontal acceleration and viscosity damping.
    static func integrateSlosh(
        offset: CGFloat,
        velocity: CGFloat,
        horizontalAcceleration: CGFloat,
        tiltRadians: CGFloat,
        viscosity: CGFloat,
        deltaTime: CGFloat
    ) -> (offset: CGFloat, velocity: CGFloat) {
        let dt = max(0, deltaTime)
        guard dt > 0 else { return (offset, velocity) }

        // Acceleration from motion + gravity-like pull from cup tilt.
        let drive = -horizontalAcceleration * 0.004 - sin(tiltRadians) * 6.0
        let damping = max(0.05, viscosity)
        var nextVelocity = velocity + drive * dt
        nextVelocity *= exp(-damping * dt)
        var nextOffset = offset + nextVelocity * dt
        // Soft spring back toward level.
        nextVelocity += -nextOffset * 8.0 * dt
        nextOffset = min(1, max(-1, nextOffset))
        return (nextOffset, nextVelocity)
    }

    /// Fill lost per second when tilted past the overflow threshold.
    static func spillRate(
        fillLevel: CGFloat,
        tiltRadians: CGFloat,
        overflowThreshold: CGFloat,
        pourSpeed: CGFloat,
        viscosity: CGFloat
    ) -> CGFloat {
        let fill = min(1, max(0, fillLevel))
        guard fill > 0.001 else { return 0 }

        let tip = abs(tiltRadians)
        let threshold = max(0.05, overflowThreshold)
        guard tip > threshold else { return 0 }

        let maxTip = CGFloat.pi / 2
        let excess = min(1, (tip - threshold) / max(0.05, maxTip - threshold))
        let thickness = 1 / max(0.35, viscosity * 0.35)
        return pourSpeed * excess * fill * thickness
    }

    /// Whether the source cup can pour into the target based on proximity and tip direction.
    static func canPour(
        from sourcePosition: CGPoint,
        sourceTilt: CGFloat,
        to targetPosition: CGPoint,
        proximity: CGFloat
    ) -> Bool {
        let dx = targetPosition.x - sourcePosition.x
        let dy = targetPosition.y - sourcePosition.y
        let distance = (dx * dx + dy * dy).squareRoot()
        guard distance <= proximity, distance > 0.001 else { return false }

        // Tip sign: negative rotation spills toward +X (right), positive toward -X (left).
        let tipDirection: CGFloat = sourceTilt < 0 ? 1 : (sourceTilt > 0 ? -1 : 0)
        guard tipDirection != 0 else { return false }

        let towardTarget: CGFloat = dx >= 0 ? 1 : -1
        return tipDirection == towardTarget
    }

    /// Applies a spill over `deltaTime`, optionally transferring into a peer cup.
    static func applySpill(
        sourceFill: CGFloat,
        targetFill: CGFloat,
        spillPerSecond: CGFloat,
        transfersToTarget: Bool,
        deltaTime: CGFloat
    ) -> (sourceFill: CGFloat, targetFill: CGFloat, spilled: CGFloat) {
        let dt = max(0, deltaTime)
        let amount = min(sourceFill, max(0, spillPerSecond) * dt)
        guard amount > 0 else {
            return (sourceFill, targetFill, 0)
        }

        let nextSource = max(0, sourceFill - amount)
        if transfersToTarget {
            let nextTarget = min(1, targetFill + amount)
            let accepted = nextTarget - targetFill
            // Any overflow past a full target is lost as splash.
            return (nextSource, nextTarget, amount - accepted)
        }
        return (nextSource, targetFill, amount)
    }

    /// Clamps a fill fraction into `0...1`.
    static func clampedFill(_ value: CGFloat) -> CGFloat {
        min(1, max(0, value))
    }
}
