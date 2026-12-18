//
//  PoolInteraction.swift
//  SpriteKitShaders
//

import CoreGraphics

/// Pure interaction policy for the pool demo (testable without SpriteKit nodes).
enum PoolInteraction {
    /// Water-local radius used for leaf-drop hit testing (historical demo value).
    static let leafDropRadius: CGFloat = 160.0

    /// Returns whether a point in water-local space should spawn a leaf.
    /// Uses strict less-than to preserve pre-extraction `mouseDown` behavior.
    static func containsLeafDropPoint(
        _ pointInPool: CGPoint,
        radius: CGFloat = leafDropRadius
    ) -> Bool {
        pointInPool.distance(to: .zero) < radius
    }
}
