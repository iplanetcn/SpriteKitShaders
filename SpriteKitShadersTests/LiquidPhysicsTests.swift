//
//  LiquidPhysicsTests.swift
//  SpriteKitShadersTests
//

import XCTest
@testable import SpriteKitShaders

final class LiquidPhysicsTests: XCTestCase {

    func testClampedFillBounds() {
        XCTAssertEqual(LiquidPhysics.clampedFill(-0.2), 0, accuracy: 0.0001)
        XCTAssertEqual(LiquidPhysics.clampedFill(0.4), 0.4, accuracy: 0.0001)
        XCTAssertEqual(LiquidPhysics.clampedFill(1.5), 1, accuracy: 0.0001)
    }

    func testParticleCountMapsFill() {
        XCTAssertEqual(LiquidPhysics.particleCount(fillLevel: 0, maxParticles: 36), 0)
        XCTAssertEqual(LiquidPhysics.particleCount(fillLevel: 0.5, maxParticles: 36), 18)
        XCTAssertEqual(LiquidPhysics.particleCount(fillLevel: 1, maxParticles: 36), 36)
        XCTAssertEqual(LiquidPhysics.particleCount(fillLevel: 1.2, maxParticles: 10), 10)
    }

    func testFillLevelFromParticleCount() {
        XCTAssertEqual(LiquidPhysics.fillLevel(particleCount: 0, maxParticles: 36), 0, accuracy: 0.0001)
        XCTAssertEqual(LiquidPhysics.fillLevel(particleCount: 18, maxParticles: 36), 0.5, accuracy: 0.0001)
        XCTAssertEqual(LiquidPhysics.fillLevel(particleCount: 40, maxParticles: 36), 1, accuracy: 0.0001)
    }

    func testHigherViscosityIncreasesDamping() {
        let thin = LiquidPhysics.linearDamping(viscosity: 1)
        let thick = LiquidPhysics.linearDamping(viscosity: 6)
        XCTAssertGreaterThan(thick, thin)
    }

    func testHigherViscosityLowersRestitution() {
        let thin = LiquidPhysics.restitution(viscosity: 1)
        let thick = LiquidPhysics.restitution(viscosity: 6)
        XCTAssertGreaterThan(thin, thick)
    }

    func testLidClosedBelowThreshold() {
        XCTAssertTrue(LiquidPhysics.isLidClosed(tiltRadians: 0.2, overflowThreshold: 0.55))
        XCTAssertFalse(LiquidPhysics.isLidClosed(tiltRadians: 0.8, overflowThreshold: 0.55))
        XCTAssertFalse(LiquidPhysics.isLidClosed(tiltRadians: -0.9, overflowThreshold: 0.55))
    }

    func testPourGuidanceRequiresProximityAndTipDirection() {
        let source = CGPoint(x: 0, y: 0)
        let rightTarget = CGPoint(x: 100, y: 0)

        XCTAssertNotNil(
            LiquidPhysics.pourGuidance(
                from: source,
                sourceTilt: -0.6,
                to: rightTarget,
                proximity: 220
            )
        )
        XCTAssertNil(
            LiquidPhysics.pourGuidance(
                from: source,
                sourceTilt: 0.6,
                to: rightTarget,
                proximity: 220
            )
        )
        XCTAssertNil(
            LiquidPhysics.pourGuidance(
                from: source,
                sourceTilt: -0.6,
                to: rightTarget,
                proximity: 50
            )
        )
    }

    func testDisturbanceImpulseIgnoresTinyAcceleration() {
        let impulse = LiquidPhysics.disturbanceImpulse(
            acceleration: 10,
            waveAmplitude: 1,
            waveFrequency: 8,
            deltaTime: 1.0 / 60.0
        )
        XCTAssertEqual(impulse, 0, accuracy: 0.0001)
    }

    func testDisturbanceImpulseGrowsWithAcceleration() {
        let mild = LiquidPhysics.disturbanceImpulse(
            acceleration: 200,
            waveAmplitude: 0.5,
            waveFrequency: 8,
            deltaTime: 1.0 / 60.0
        )
        let strong = LiquidPhysics.disturbanceImpulse(
            acceleration: 2000,
            waveAmplitude: 0.5,
            waveFrequency: 8,
            deltaTime: 1.0 / 60.0
        )
        XCTAssertGreaterThan(strong, mild)
        XCTAssertGreaterThan(mild, 0)
    }

    func testSpawnPositionsRespectCount() {
        let points = LiquidPhysics.spawnPositions(
            count: 12,
            innerWidth: 90,
            innerHeight: 120,
            particleRadius: 9
        )
        XCTAssertEqual(points.count, 12)
        XCTAssertTrue(points.allSatisfy { abs($0.x) <= 50 })
    }

    func testDefaultConfigInitialFills() {
        let config = LiquidConfig.default
        XCTAssertEqual(config.leftFillLevel, 0, accuracy: 0.0001)
        XCTAssertEqual(config.rightFillLevel, 0.5, accuracy: 0.0001)
        XCTAssertEqual(config.maxParticlesPerCup, 36)
        XCTAssertGreaterThan(config.blurRadius, 0)
    }
}
