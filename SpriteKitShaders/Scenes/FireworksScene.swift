//
//  FireworksScene.swift
//  SpriteKitShaders
//

import SpriteKit

/// Demo scene that triggers `FireworksEffect` on click and optional auto-launch volleys.
final class FireworksScene: SKScene {

    /// Live parameters from the inspector; applied on each new launch.
    private(set) var config: FireworksConfig = .default

    private static let autoLaunchActionKey = "fireworks.autoLaunch"
    private static let groundY: CGFloat = -260
    private static let launchHalfWidth: CGFloat = 280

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

    // MARK: - Config

    /// Updates live config; restarts auto-launch only when enablement/interval change.
    func applyConfig(_ config: FireworksConfig) {
        let shouldRefreshAuto =
            config.autoLaunchEnabled != self.config.autoLaunchEnabled
            || abs(config.autoLaunchInterval - self.config.autoLaunchInterval) > 0.001
        self.config = config
        FireworkSparkShader.applyUniforms(from: config)
        if shouldRefreshAuto {
            refreshAutoLaunch()
        }
    }

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        refreshAutoLaunch()
    }

    // MARK: - Input

    override func mouseDown(with event: NSEvent) {
        super.mouseDown(with: event)
        let point = event.location(in: self)
        launchFirework(at: CGPoint(x: point.x, y: Self.groundY))
    }

    // MARK: - Private

    private func configureBackground() {
        let sky = SKSpriteNode(color: .clear, size: size)
        sky.zPosition = -10
        addChild(sky)

        let hint = SKLabelNode(text: "Click to launch · Auto launch in inspector")
        hint.fontName = "HelveticaNeue"
        hint.fontSize = 16
        hint.fontColor = SKColor(white: 0.75, alpha: 0.85)
        hint.position = CGPoint(x: 0, y: -size.height * 0.42)
        hint.zPosition = 1
        addChild(hint)
    }

    private func refreshAutoLaunch() {
        removeAction(forKey: Self.autoLaunchActionKey)
        guard config.autoLaunchEnabled, config.autoLaunchRandomCount > 0 else { return }

        let interval = max(0.6, config.autoLaunchInterval)
        let loop = SKAction.repeatForever(.sequence([
            .run { [weak self] in self?.launchAutoVolley() },
            .wait(forDuration: interval)
        ]))
        run(loop, withKey: Self.autoLaunchActionKey)
    }

    private func launchAutoVolley() {
        let count = FireworksRandom.autoLaunchCount(maxCount: config.autoLaunchRandomCount)
        guard count > 0 else { return }

        for index in 0..<count {
            let delay = TimeInterval(index) * 0.12
            let x = FireworksRandom.launchOriginX(halfWidth: Self.launchHalfWidth)
            run(.sequence([
                .wait(forDuration: delay),
                .run { [weak self] in
                    self?.launchFirework(at: CGPoint(x: x, y: Self.groundY))
                }
            ]))
        }
    }

    private func launchFirework(at origin: CGPoint) {
        FireworksEffect.play(in: self, at: origin, config: config)
    }
}
