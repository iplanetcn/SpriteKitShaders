//
//  LiquidPhysicsCategory.swift
//  SpriteKitShaders
//

import Foundation

/// Bit masks for liquid particle / cup collision.
enum LiquidPhysicsCategory {
    static let fluid: UInt32 = 0x1 << 0
    static let cupWall: UInt32 = 0x1 << 1
    static let cupLid: UInt32 = 0x1 << 2
    static let ground: UInt32 = 0x1 << 3
}
