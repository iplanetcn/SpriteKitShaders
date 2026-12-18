//
//  PoolInteractionTests.swift
//  SpriteKitShadersTests
//

import XCTest
@testable import SpriteKitShaders

final class PoolInteractionTests: XCTestCase {

    func testDistanceToOrigin() {
        let point = CGPoint(x: 3, y: 4)
        XCTAssertEqual(point.distance(to: .zero), 5, accuracy: 0.0001)
    }

    func testInsideLeafDropZone() {
        XCTAssertTrue(PoolInteraction.containsLeafDropPoint(CGPoint(x: 0, y: 0)))
        XCTAssertTrue(PoolInteraction.containsLeafDropPoint(CGPoint(x: 100, y: 0)))
        XCTAssertTrue(
            PoolInteraction.containsLeafDropPoint(
                CGPoint(x: PoolInteraction.leafDropRadius - 0.01, y: 0)
            )
        )
    }

    func testBoundaryAndOutsideLeafDropZone() {
        XCTAssertFalse(
            PoolInteraction.containsLeafDropPoint(
                CGPoint(x: PoolInteraction.leafDropRadius, y: 0)
            )
        )
        XCTAssertFalse(PoolInteraction.containsLeafDropPoint(CGPoint(x: 200, y: 0)))
    }

    func testCustomRadius() {
        XCTAssertTrue(PoolInteraction.containsLeafDropPoint(CGPoint(x: 5, y: 0), radius: 10))
        XCTAssertFalse(PoolInteraction.containsLeafDropPoint(CGPoint(x: 10, y: 0), radius: 10))
    }
}
