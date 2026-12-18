//
//  UtilityExtensions.swift
//  SpriteKitShaders
//
//  Created by Matthew Reagan on 8/3/18.
//  Copyright © 2018 Matt Reagan. All rights reserved.
//

import SpriteKit

extension CGPoint {
    func distance(to otherPoint: CGPoint) -> CGFloat {
        let xDelta = x - otherPoint.x
        let yDelta = y - otherPoint.y
        return ((xDelta * xDelta) + (yDelta * yDelta)).squareRoot()
    }
}

extension SKAction {
    func byEasingIn() -> SKAction {
        self.timingMode = .easeIn
        return self
    }

    func byEasingInOut() -> SKAction {
        self.timingMode = .easeInEaseOut
        return self
    }

    func byEasingOut() -> SKAction {
        self.timingMode = .easeOut
        return self
    }
}

enum Random {
    /// Seeds with the current wall-clock time (production default).
    static func seed() {
        seed(Int(time(nil)))
    }

    /// Seeds with an explicit value so sequences are reproducible across runs.
    static func seed(_ value: Int) {
        srand48(value)
    }

    static func between0And1() -> Float {
        Float(drand48())
    }
}
