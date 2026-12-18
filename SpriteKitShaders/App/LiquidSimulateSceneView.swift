//
//  LiquidSimulateSceneView.swift
//  SpriteKitShaders
//

import SpriteKit
import SwiftUI

/// Hosts the LiquidSimulate demo scene with a live config binding.
struct LiquidSimulateSceneView: View {
    @Binding var config: LiquidConfig
    @State private var scene = LiquidSimulateScene.makeDemoScene(size: DemoConfig.size)

    var body: some View {
        SpriteView(
            scene: scene,
            debugOptions: [.showsFPS, .showsNodeCount]
        )
        .frame(
            minWidth: DemoConfig.size.width,
            minHeight: DemoConfig.size.height
        )
        .onAppear {
            bindFillSync()
            scene.applyConfig(config)
        }
        .onChange(of: config) { _, newValue in
            scene.applyConfig(newValue)
        }
    }

    private func bindFillSync() {
        scene.onFillLevelsChanged = { left, right in
            // Avoid redundant writes that re-trigger onChange with identical values.
            if abs(config.leftFillLevel - left) > 0.002 {
                config.leftFillLevel = left
            }
            if abs(config.rightFillLevel - right) > 0.002 {
                config.rightFillLevel = right
            }
        }
    }
}

#Preview {
    LiquidSimulateScenePreviewHost()
}

private struct LiquidSimulateScenePreviewHost: View {
    @State private var config = LiquidConfig.default

    var body: some View {
        LiquidSimulateSceneView(config: $config)
    }
}
