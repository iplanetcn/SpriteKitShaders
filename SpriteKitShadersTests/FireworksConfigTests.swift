//
//  FireworksConfigTests.swift
//  SpriteKitShadersTests
//

import XCTest
@testable import SpriteKitShaders

final class FireworksConfigTests: XCTestCase {

    func testTotalEffectDurationIncludesLaunchBurstAndMargin() {
        let config = FireworksConfig.default
        let expected =
            config.launchDuration
            + TimeInterval(config.burstParticleLifetime + config.burstParticleLifetimeRange)
            + config.cleanupMargin
        XCTAssertEqual(config.totalEffectDuration, expected, accuracy: 0.0001)
    }

    func testMaxBurstParticleLifetimeUsesLifetimePlusRange() {
        var config = FireworksConfig.default
        config.burstParticleLifetime = 2
        config.burstParticleLifetimeRange = 0.5
        XCTAssertEqual(config.maxBurstParticleLifetime, 2.5, accuracy: 0.0001)
    }

    func testUnitMappedInterpolatesRange() {
        XCTAssertEqual(FireworksRandom.unitMapped(lower: 10, upper: 20, unit: 0), 10, accuracy: 0.0001)
        XCTAssertEqual(FireworksRandom.unitMapped(lower: 10, upper: 20, unit: 1), 20, accuracy: 0.0001)
        XCTAssertEqual(FireworksRandom.unitMapped(lower: 10, upper: 20, unit: 0.5), 15, accuracy: 0.0001)
    }

    func testColorIndexCoversPaletteBounds() {
        XCTAssertEqual(FireworksRandom.colorIndex(count: 6, unit: 0), 0)
        XCTAssertEqual(FireworksRandom.colorIndex(count: 6, unit: 0.999), 5)
        XCTAssertEqual(FireworksRandom.colorIndex(count: 1, unit: 0.8), 0)
        XCTAssertEqual(FireworksRandom.colorIndex(count: 0, unit: 0.5), 0)
    }

    func testFullCircleEmissionAngleRangeIsTwoPi() {
        XCTAssertEqual(
            FireworksRandom.fullCircleEmissionAngleRange,
            .pi * 2,
            accuracy: 0.0001
        )
    }

    func testJitteredLaunchDurationStaysPositive() {
        let base: TimeInterval = 0.85
        for unit in [Float(0), 0.5, 1] {
            let value = FireworksRandom.jitteredLaunchDuration(base: base, spread: 0.2, unit: unit)
            XCTAssertGreaterThanOrEqual(value, 0.35)
        }
    }

    func testLaunchDriftXIsSymmetricAroundZero() {
        XCTAssertEqual(FireworksRandom.launchDriftX(jitter: 40, unit: 0), -40, accuracy: 0.0001)
        XCTAssertEqual(FireworksRandom.launchDriftX(jitter: 40, unit: 0.5), 0, accuracy: 0.0001)
        XCTAssertEqual(FireworksRandom.launchDriftX(jitter: 40, unit: 1), 40, accuracy: 0.0001)
    }

    func testDefaultBurstCountsAreBounded() {
        let config = FireworksConfig.default
        XCTAssertGreaterThan(config.burstParticleCount, 0)
        XCTAssertLessThanOrEqual(config.burstParticleCount, 120)
        XCTAssertGreaterThan(config.burstEmitterCount, 0)
        XCTAssertLessThanOrEqual(config.burstEmitterCount, 8)
        XCTAssertLessThan(config.gravityY, 0)
    }

    func testGravityMagnitudeMapsToNegativeY() {
        var config = FireworksConfig.default
        config.gravityMagnitude = 320
        XCTAssertEqual(config.gravityY, -320, accuracy: 0.0001)
        XCTAssertEqual(config.gravityMagnitude, 320, accuracy: 0.0001)

        config.gravityMagnitude = -50
        XCTAssertEqual(config.gravityY, -50, accuracy: 0.0001)
    }

    func testAutoLaunchCountIsWithinOneToMax() {
        XCTAssertEqual(FireworksRandom.autoLaunchCount(maxCount: 0, unit: 0.5), 0)
        XCTAssertEqual(FireworksRandom.autoLaunchCount(maxCount: 1, unit: 0.9), 1)
        XCTAssertEqual(FireworksRandom.autoLaunchCount(maxCount: 4, unit: 0), 1)
        XCTAssertEqual(FireworksRandom.autoLaunchCount(maxCount: 4, unit: 0.999), 4)
    }

    func testDefaultAutoLaunchSettings() {
        let config = FireworksConfig.default
        XCTAssertTrue(config.autoLaunchEnabled)
        XCTAssertGreaterThanOrEqual(config.autoLaunchRandomCount, 1)
        XCTAssertLessThanOrEqual(config.autoLaunchRandomCount, 8)
        XCTAssertGreaterThan(config.autoLaunchInterval, 0)
    }

    func testDefaultShaderSettingsEnabled() {
        let config = FireworksConfig.default
        XCTAssertTrue(config.shaderEnabled)
        XCTAssertGreaterThanOrEqual(config.shaderFlickerStrength, 0)
        XCTAssertGreaterThanOrEqual(config.shaderWarpStrength, 0)
        XCTAssertGreaterThan(config.shaderHueRange, 0)
    }

    func testSparkShaderAttributesSpreadHueAroundZero() {
        let low = FireworkSparkShader.attributes(hueRange: 0.5, unitHue: 0, unitSeed: 0.25)
        let mid = FireworkSparkShader.attributes(hueRange: 0.5, unitHue: 0.5, unitSeed: 0.5)
        let high = FireworkSparkShader.attributes(hueRange: 0.5, unitHue: 1, unitSeed: 0.75)
        XCTAssertEqual(low.hue, -0.5, accuracy: 0.0001)
        XCTAssertEqual(mid.hue, 0, accuracy: 0.0001)
        XCTAssertEqual(high.hue, 0.5, accuracy: 0.0001)
        XCTAssertEqual(low.seed, 0.25, accuracy: 0.0001)
    }
}
