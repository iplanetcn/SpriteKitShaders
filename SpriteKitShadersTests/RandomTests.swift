//
//  RandomTests.swift
//  SpriteKitShadersTests
//

import XCTest
@testable import SpriteKitShaders

final class RandomTests: XCTestCase {

    func testSameSeedProducesIdenticalSequence() {
        let seed = 42
        let count = 32

        Random.seed(seed)
        let first = (0..<count).map { _ in Random.between0And1() }

        Random.seed(seed)
        let second = (0..<count).map { _ in Random.between0And1() }

        XCTAssertEqual(first, second)
    }

    func testDifferentSeedsDiverge() {
        Random.seed(1)
        let a = (0..<16).map { _ in Random.between0And1() }

        Random.seed(2)
        let b = (0..<16).map { _ in Random.between0And1() }

        XCTAssertNotEqual(a, b)
    }

    func testParameterlessSeedRemainsCallable() {
        Random.seed()
        let sample = Random.between0And1()
        XCTAssertGreaterThanOrEqual(sample, 0)
        XCTAssertLessThan(sample, 1)
    }
}
