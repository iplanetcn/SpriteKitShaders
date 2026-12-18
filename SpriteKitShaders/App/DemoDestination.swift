//
//  DemoDestination.swift
//  SpriteKitShaders
//

import Foundation

/// Sidebar destinations for the demo browser.
enum DemoDestination: String, Hashable, CaseIterable, Identifiable {
    case waterShader = "water-shader"
    case fireworks = "fireworks"
    case liquidSimulate = "liquid-simulate"

    var id: String { rawValue }

    /// Sidebar row title (matches the destination raw value).
    var title: String { rawValue }
}
