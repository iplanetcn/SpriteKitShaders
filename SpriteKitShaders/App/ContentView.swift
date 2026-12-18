//
//  ContentView.swift
//  SpriteKitShaders
//
//  For LICENSE information please see SpriteKitShadersApp.swift.
//

import SwiftUI

struct ContentView: View {
    @State private var selection: DemoDestination? = .waterShader

    var body: some View {
        NavigationSplitView {
            List(DemoDestination.allCases, selection: $selection) { destination in
                Text(destination.title)
                    .tag(destination)
            }
            .navigationSplitViewColumnWidth(min: 160, ideal: 180, max: 240)
        } detail: {
            switch selection {
            case .waterShader, .none:
                WaterShaderSceneView()
            case .fireworks:
                FireworksSceneView()
            }
        }
    }
}

#Preview {
    ContentView()
}
