//
//  FireworksSceneView.swift
//  SpriteKitShaders
//

import SpriteKit
import SwiftUI

/// Hosts the reusable fireworks demo scene.
struct FireworksSceneView: View {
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
    }
}

#Preview {
    FireworksSceneView()
}
