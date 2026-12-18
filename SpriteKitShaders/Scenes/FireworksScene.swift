//
//  FireworksScene.swift
//  SpriteKitShaders
//

import SpriteKit

/// Demo scene that repeatedly triggers `FireworksEffect` on click (and once at start).
final class FireworksScene: SKScene {

    /// Live parameters from the inspector; applied on each new launch.
    var config: FireworksConfig = .default

    // MARK: - Factory

    static func makeDemoScene(size: CGSize = DemoConfig.size) -> FireworksScene {
        let scene = FireworksScene(size: size)
        scene.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        scene.backgroundColor = SKColor(red: 0.04, green: 0.05, blue: 0.12, alpha: 1)
        scene.scaleMode = .aspectFit
        return scene
    }

    // MARK: - Init

    override init(size: CGSize) {
        super.init(size: size)
        configureBackground()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        // One automatic shot so the destination is immediately demonstrative.
        run(.sequence([
            .wait(forDuration: 0.35),
            .run { [weak self] in
                self?.launchFirework(at: CGPoint(x: 0, y: Self.groundY))
            }
        ]))
    }

    // MARK: - Input

    override func mouseDown(with event: NSEvent) {
        super.mouseDown(with: event)
        let point = event.location(in: self)
        launchFirework(at: CGPoint(x: point.x, y: Self.groundY))
    }

    // MARK: - Private

    private static let groundY: CGFloat = -260

    private func configureBackground() {
        let sky = SKSpriteNode(color: .clear, size: size)
        sky.zPosition = -10
        addChild(sky)

        let hint = SKLabelNode(text: "Click to launch fireworks")
        hint.fontName = "HelveticaNeue"
        hint.fontSize = 16
        hint.fontColor = SKColor(white: 0.75, alpha: 0.85)
        hint.position = CGPoint(x: 0, y: -size.height * 0.42)
        hint.zPosition = 1
        addChild(hint)
    }

    private func launchFirework(at origin: CGPoint) {
        FireworksEffect.play(in: self, at: origin, config: config)
    }
}
