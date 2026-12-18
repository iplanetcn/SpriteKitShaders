//
//  FireworksConfig.swift
//  SpriteKitShaders
//

import CoreGraphics
import Foundation

/// Immutable defaults and key parameters for the reusable fireworks effect.
struct FireworksConfig: Equatable {
    // MARK: - Launch (rocket)

    /// Seconds for the rocket to reach apex.
    var launchDuration: TimeInterval
    /// Upward travel distance in scene points.
    var launchHeight: CGFloat
    /// Horizontal drift amplitude applied once per shot (±).
    var launchHorizontalJitter: CGFloat
    /// Trail emitter birth rate while ascending.
    var rocketBirthRate: CGFloat
    /// Trail particle lifetime (seconds).
    var rocketParticleLifetime: CGFloat
    /// Trail particle speed.
    var rocketParticleSpeed: CGFloat

    // MARK: - Burst

    /// Finite particles emitted by each colored burst emitter.
    var burstParticleCount: Int
    /// Number of colored emitters spawned at apex (multicolor shell).
    var burstEmitterCount: Int
    /// Base radial speed of burst particles.
    var burstParticleSpeed: CGFloat
    /// Random speed variance (±).
    var burstParticleSpeedRange: CGFloat
    /// Burst particle lifetime (seconds).
    var burstParticleLifetime: CGFloat
    /// Lifetime variance (±).
    var burstParticleLifetimeRange: CGFloat
    /// Downward acceleration (gravity); negative Y in SpriteKit.
    var gravityY: CGFloat
    /// Starting particle scale.
    var burstParticleScale: CGFloat
    /// Particle scale variance (±).
    var burstParticleScaleRange: CGFloat
    /// Extra wait after last particle dies before node cleanup.
    var cleanupMargin: TimeInterval

    // MARK: - Auto launch (demo)

    /// When true, the demo scene periodically launches random volleys.
    var autoLaunchEnabled: Bool
    /// Each auto volley fires a random count in `1...autoLaunchRandomCount`.
    var autoLaunchRandomCount: Int
    /// Seconds between the start of consecutive auto volleys.
    var autoLaunchInterval: TimeInterval

    // MARK: - Spark shader

    /// Attach `fireworkSparkShader` to each spark sprite when true.
    var shaderEnabled: Bool
    /// Global hue rotation (radians) applied in the fragment shader.
    var shaderHueShift: CGFloat
    /// Per-spark random hue spread (± radians) via `a_hueShift`.
    var shaderHueRange: CGFloat
    /// Strength of flickering bright edges.
    var shaderFlickerStrength: CGFloat
    /// Local UV warp amplitude.
    var shaderWarpStrength: CGFloat
    /// Edge flicker oscillation speed.
    var shaderFlickerSpeed: CGFloat
    /// UV warp animation speed.
    var shaderWarpSpeed: CGFloat

    // MARK: - Defaults

    static let `default` = FireworksConfig(
        launchDuration: 0.85,
        launchHeight: 280,
        launchHorizontalJitter: 40,
        rocketBirthRate: 90,
        rocketParticleLifetime: 0.35,
        rocketParticleSpeed: 40,
        burstParticleCount: 55,
        burstEmitterCount: 4,
        burstParticleSpeed: 180,
        burstParticleSpeedRange: 70,
        burstParticleLifetime: 1.6,
        burstParticleLifetimeRange: 0.45,
        gravityY: -280,
        burstParticleScale: 0.12,
        burstParticleScaleRange: 0.06,
        cleanupMargin: 0.25,
        autoLaunchEnabled: true,
        autoLaunchRandomCount: 3,
        autoLaunchInterval: 2.2,
        shaderEnabled: true,
        shaderHueShift: 0,
        shaderHueRange: 0.55,
        shaderFlickerStrength: 0.55,
        shaderWarpStrength: 0.014,
        shaderFlickerSpeed: 18,
        shaderWarpSpeed: 1.5
    )

    // MARK: - Derived timing

    /// Maximum time a burst particle can remain after birth.
    var maxBurstParticleLifetime: TimeInterval {
        TimeInterval(burstParticleLifetime + burstParticleLifetimeRange)
    }

    /// Total container lifetime from trigger until safe cleanup.
    var totalEffectDuration: TimeInterval {
        launchDuration + maxBurstParticleLifetime + cleanupMargin
    }

    /// Positive gravity magnitude for UI; maps to negative `gravityY` in SpriteKit.
    var gravityMagnitude: CGFloat {
        get { abs(gravityY) }
        set { gravityY = -abs(newValue) }
    }
}

/// Pure helpers for fireworks randomness and direction (no `SKNode` dependency).
enum FireworksRandom {
    /// Maps `Random.between0And1()` into `[lower, upper)`.
    static func unitMapped(lower: CGFloat, upper: CGFloat, unit: Float = Random.between0And1()) -> CGFloat {
        lower + (upper - lower) * CGFloat(unit)
    }

    /// Picks a palette index in `0..<count` from a unit random sample.
    static func colorIndex(count: Int, unit: Float = Random.between0And1()) -> Int {
        guard count > 0 else { return 0 }
        let scaled = Int(floor(Double(unit) * Double(count)))
        return min(count - 1, max(0, scaled))
    }

    /// Full-circle emission: base angle 0 with range `2π` (SpriteKit radians).
    static var fullCircleEmissionAngleRange: CGFloat { .pi * 2 }

    /// Slight random launch duration around a base value.
    static func jitteredLaunchDuration(
        base: TimeInterval,
        spread: TimeInterval = 0.2,
        unit: Float = Random.between0And1()
    ) -> TimeInterval {
        let delta = (TimeInterval(unit) - 0.5) * 2 * spread
        return max(0.35, base + delta)
    }

    /// Horizontal offset for rocket apex (±jitter).
    static func launchDriftX(jitter: CGFloat, unit: Float = Random.between0And1()) -> CGFloat {
        (CGFloat(unit) - 0.5) * 2 * jitter
    }

    /// Random volley size in `1...maxCount` (clamped to at least 1 when maxCount > 0).
    static func autoLaunchCount(maxCount: Int, unit: Float = Random.between0And1()) -> Int {
        guard maxCount > 0 else { return 0 }
        if maxCount == 1 { return 1 }
        return colorIndex(count: maxCount, unit: unit) + 1
    }

    /// Random horizontal launch foot within half-width.
    static func launchOriginX(halfWidth: CGFloat, unit: Float = Random.between0And1()) -> CGFloat {
        unitMapped(lower: -halfWidth, upper: halfWidth, unit: unit)
    }
}
