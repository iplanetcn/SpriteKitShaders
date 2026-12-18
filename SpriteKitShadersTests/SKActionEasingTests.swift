//
//  SKActionEasingTests.swift
//  SpriteKitShadersTests
//

import SpriteKit
import XCTest
@testable import SpriteKitShaders

final class SKActionEasingTests: XCTestCase {
    func testByEasingInSetsEaseIn() {
        let action = SKAction.wait(forDuration: 0.1).byEasingIn()
        XCTAssertEqual(action.timingMode, .easeIn)
    }

    func testByEasingInOutSetsEaseInEaseOut() {
        let action = SKAction.wait(forDuration: 0.1).byEasingInOut()
        XCTAssertEqual(action.timingMode, .easeInEaseOut)
    }

    func testByEasingOutSetsEaseOut() {
        let action = SKAction.wait(forDuration: 0.1).byEasingOut()
        XCTAssertEqual(action.timingMode, .easeOut)
    }
}
