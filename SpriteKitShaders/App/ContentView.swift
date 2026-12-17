//
//  ContentView.swift
//  SpriteKitShaders
//
//  For LICENSE information please see SpriteKitShadersApp.swift.
//

import AppKit
import SpriteKit
import SwiftUI

enum DemoWindow {
    static let size = CGSize(width: 700, height: 600)
}

struct ContentView: View {
    @State private var scene = PoolScene.makeDemoScene(size: DemoWindow.size)

    var body: some View {
        SpriteView(
            scene: scene,
            debugOptions: [.showsFPS, .showsNodeCount]
        )
        .frame(width: DemoWindow.size.width, height: DemoWindow.size.height)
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
//        window.setContentSize(DemoWindow.size)
//        window.backgroundColor = .black
//        window.isMovableByWindowBackground = true
//    }
//}

#Preview {
    ContentView()
}
