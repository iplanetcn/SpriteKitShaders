//
//  WaterShaderSceneView.swift
//  SpriteKitShaders
//

import SpriteKit
import SwiftUI

/// Hosts the existing water shader `PoolScene` without altering scene logic.
struct WaterShaderSceneView: View {
    @State private var scene = PoolScene.makeDemoScene(size: DemoConfig.size)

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
    WaterShaderSceneView()
}
