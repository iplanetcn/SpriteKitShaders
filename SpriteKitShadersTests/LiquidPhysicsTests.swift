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

    func testSpillRateZeroBelowThreshold() {
        let rate = LiquidPhysics.spillRate(
            fillLevel: 0.8,
            tiltRadians: 0.2,
            overflowThreshold: 0.45,
            pourSpeed: 0.35,
            viscosity: 2.8
        )
        XCTAssertEqual(rate, 0, accuracy: 0.0001)
    }

    func testSpillRateIncreasesWithTipAndFill() {
        let shallow = LiquidPhysics.spillRate(
            fillLevel: 0.2,
            tiltRadians: 1.0,
            overflowThreshold: 0.45,
            pourSpeed: 0.35,
            viscosity: 2.8
        )
        let deep = LiquidPhysics.spillRate(
            fillLevel: 0.9,
            tiltRadians: 1.0,
            overflowThreshold: 0.45,
            pourSpeed: 0.35,
            viscosity: 2.8
        )
        XCTAssertGreaterThan(deep, shallow)
        XCTAssertGreaterThan(shallow, 0)
    }

    func testSpillRateZeroWhenEmpty() {
        let rate = LiquidPhysics.spillRate(
            fillLevel: 0,
            tiltRadians: 1.2,
            overflowThreshold: 0.45,
            pourSpeed: 0.5,
            viscosity: 1
        )
        XCTAssertEqual(rate, 0, accuracy: 0.0001)
    }

    func testHigherViscositySlowsSpill() {
        let thin = LiquidPhysics.spillRate(
            fillLevel: 0.8,
            tiltRadians: 1.0,
            overflowThreshold: 0.4,
            pourSpeed: 0.5,
            viscosity: 1
        )
        let thick = LiquidPhysics.spillRate(
            fillLevel: 0.8,
            tiltRadians: 1.0,
            overflowThreshold: 0.4,
            pourSpeed: 0.5,
            viscosity: 6
        )
        XCTAssertGreaterThan(thin, thick)
    }

    func testCanPourRequiresProximityAndTipDirection() {
        let source = CGPoint(x: 0, y: 0)
        let rightTarget = CGPoint(x: 100, y: 0)

        XCTAssertTrue(
            LiquidPhysics.canPour(
                from: source,
                sourceTilt: -0.6,
                to: rightTarget,
                proximity: 220
            )
        )
        XCTAssertFalse(
            LiquidPhysics.canPour(
                from: source,
                sourceTilt: 0.6,
                to: rightTarget,
                proximity: 220
            )
        )
        XCTAssertFalse(
            LiquidPhysics.canPour(
                from: source,
                sourceTilt: -0.6,
                to: rightTarget,
                proximity: 50
            )
        )
    }

    func testApplySpillTransfersToTarget() {
        let result = LiquidPhysics.applySpill(
            sourceFill: 0.5,
            targetFill: 0.2,
            spillPerSecond: 0.5,
            transfersToTarget: true,
            deltaTime: 0.2
        )
        XCTAssertEqual(result.sourceFill, 0.4, accuracy: 0.0001)
        XCTAssertEqual(result.targetFill, 0.3, accuracy: 0.0001)
        XCTAssertEqual(result.spilled, 0, accuracy: 0.0001)
    }

    func testApplySpillLostWhenNotTransferring() {
        let result = LiquidPhysics.applySpill(
            sourceFill: 0.5,
            targetFill: 0.2,
            spillPerSecond: 0.5,
            transfersToTarget: false,
            deltaTime: 0.2
        )
        XCTAssertEqual(result.sourceFill, 0.4, accuracy: 0.0001)
        XCTAssertEqual(result.targetFill, 0.2, accuracy: 0.0001)
        XCTAssertEqual(result.spilled, 0.1, accuracy: 0.0001)
    }

    func testApplySpillCapsTargetAtOne() {
        let result = LiquidPhysics.applySpill(
            sourceFill: 0.5,
            targetFill: 0.95,
            spillPerSecond: 1.0,
            transfersToTarget: true,
            deltaTime: 0.2
        )
        XCTAssertEqual(result.targetFill, 1.0, accuracy: 0.0001)
        XCTAssertEqual(result.spilled, 0.15, accuracy: 0.0001)
        XCTAssertEqual(result.sourceFill, 0.3, accuracy: 0.0001)
    }

    func testIntegrateSloshDampsTowardRest() {
        var offset: CGFloat = 0.8
        var velocity: CGFloat = 0
        for _ in 0..<120 {
            let next = LiquidPhysics.integrateSlosh(
                offset: offset,
                velocity: velocity,
                horizontalAcceleration: 0,
                tiltRadians: 0,
                viscosity: 3,
                deltaTime: 1.0 / 60.0
            )
            offset = next.offset
            velocity = next.velocity
        }
        XCTAssertLessThan(abs(offset), 0.15)
        XCTAssertLessThan(abs(velocity), 0.4)
    }

    func testDefaultConfigInitialFills() {
        let config = LiquidConfig.default
        XCTAssertEqual(config.leftFillLevel, 0, accuracy: 0.0001)
        XCTAssertEqual(config.rightFillLevel, 0.5, accuracy: 0.0001)
        XCTAssertGreaterThan(config.pourSpeed, 0)
        XCTAssertGreaterThan(config.overflowThreshold, 0)
    }
}
