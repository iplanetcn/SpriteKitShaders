//
//  ContentView.swift
//  SpriteKitShaders
//
//  For LICENSE information please see SpriteKitShadersApp.swift.
//

import SwiftUI

struct ContentView: View {
    @State private var selection: DemoDestination? = .waterShader
    @State private var showInspector = false
    @State private var fireworksConfig = FireworksConfig.default
    @State private var liquidConfig = LiquidConfig.default

    var body: some View {
        NavigationSplitView {
            List(DemoDestination.allCases, selection: $selection) { destination in
                Text(destination.title)
                    .tag(destination)
            }
            .navigationSplitViewColumnWidth(min: 160, ideal: 180, max: 240)
        } detail: {
            detailContent
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            showInspector.toggle()
                        } label: {
                            Label("Inspector", systemImage: "sidebar.trailing")
                        }
                        .help("Toggle inspector")
                    }
                }
                .inspector(isPresented: $showInspector) {
                    inspectorContent
                        .inspectorColumnWidth(min: 240, ideal: DemoConfig.inspectorIdealWidth, max: 360)
                }
        }
    }

    @ViewBuilder
    private var detailContent: some View {
        switch selection {
        case .waterShader, .none:
            WaterShaderSceneView()
        case .fireworks:
            FireworksSceneView(config: $fireworksConfig)
        case .liquidSimulate:
            LiquidSimulateSceneView(config: $liquidConfig)
        }
    }

    @ViewBuilder
    private var inspectorContent: some View {
        switch selection {
        case .fireworks:
            FireworksInspectorView(config: $fireworksConfig)
        case .liquidSimulate:
            LiquidInspectorView(config: $liquidConfig)
        case .waterShader, .none:
            ContentUnavailableView(
                "No Parameters",
                systemImage: "slider.horizontal.3",
                description: Text("Select fireworks or liquid-simulate to adjust parameters.")
            )
        }
    }
}

#Preview {
    ContentView()
}
