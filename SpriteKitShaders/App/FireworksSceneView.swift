//
//  FireworksSceneView.swift
//  SpriteKitShaders
//

import SpriteKit
import SwiftUI

/// Hosts the reusable fireworks demo scene with a live config binding.
struct FireworksSceneView: View {
    @Binding var config: FireworksConfig
    @State private var scene = FireworksScene.makeDemoScene(size: DemoConfig.size)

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
            scene.applyConfig(config)
        }
        .onChange(of: config) { _, newValue in
            scene.applyConfig(newValue)
        }
    }
}

#Preview {
    FireworksScenePreviewHost()
}

private struct FireworksScenePreviewHost: View {
    @State private var config = FireworksConfig.default

    var body: some View {
        FireworksSceneView(config: $config)
    }
}
