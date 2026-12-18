//
//  ContentView.swift
//  SpriteKitShaders
//
//  For LICENSE information please see SpriteKitShadersApp.swift.
//

import AppKit
import SpriteKit
import SwiftUI

struct ContentView: View {
    @State private var scene = PoolScene.makeDemoScene(size: DemoConfig.size)

    var body: some View {
        SpriteView(
            scene: scene,
            debugOptions: [.showsFPS, .showsNodeCount]
        )
        .frame(width: DemoConfig.size.width, height: DemoConfig.size.height)
        //.background(WindowConfigurator())
    }
}

/// Fixed 700×600 content, transparent title bar, content drawn edge-to-edge.
//private struct WindowConfigurator: NSViewRepresentable {
//    func makeNSView(context: Context) -> NSView {
//        let view = NSView()
//        DispatchQueue.main.async { configure(view.window) }
//        return view
//    }
//
//    func updateNSView(_ nsView: NSView, context: Context) {
//        DispatchQueue.main.async { configure(nsView.window) }
//    }
//
//    private func configure(_ window: NSWindow?) {
//        guard let window else { return }
//
//        window.titleVisibility = .hidden
//        window.titlebarAppearsTransparent = true
//        window.styleMask.insert(.fullSizeContentView)
//        window.styleMask.remove(.resizable)
//        window.setContentSize(DemoConfig.size)
//        window.backgroundColor = .black
//        window.isMovableByWindowBackground = true
//    }
//}

#Preview {
    ContentView()
}
