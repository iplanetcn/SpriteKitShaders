//
//  DemoConfigTests.swift
//  SpriteKitShadersTests
//

import XCTest
@testable import SpriteKitShaders

final class DemoConfigTests: XCTestCase {
    func testDemoSizeMatchesHistoricalWindow() {
        XCTAssertEqual(DemoConfig.size.width, 700)
        XCTAssertEqual(DemoConfig.size.height, 600)
    }

    func testSidebarIdealWidthIsPositive() {
        XCTAssertGreaterThan(DemoConfig.sidebarIdealWidth, 0)
    }

    func testInspectorIdealWidthIsPositive() {
        XCTAssertGreaterThan(DemoConfig.inspectorIdealWidth, 0)
    }
}
