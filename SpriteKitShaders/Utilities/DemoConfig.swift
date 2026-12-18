//
//  DemoConfig.swift
//  SpriteKitShaders
//

import CoreGraphics

/// Shared demo shell configuration (window + default scene size).
enum DemoConfig {
    static let size = CGSize(width: 700, height: 600)

    /// Ideal sidebar column width for `NavigationSplitView` default window sizing.
    static let sidebarIdealWidth: CGFloat = 180

    /// Ideal trailing inspector column width.
    static let inspectorIdealWidth: CGFloat = 280
}
