//
//  FireworksEffect.swift
//  SpriteKitShaders
//

import SpriteKit

/// Reusable fireworks: launch trail → multicolor radial burst → gravity / flicker / fade → cleanup.
enum FireworksEffect {

    /// Festive burst palette (sRGB).
    static let palette: [SKColor] = [
        SKColor(red: 1.00, green: 0.35, blue: 0.30, alpha: 1),
        SKColor(red: 1.00, green: 0.85, blue: 0.25, alpha: 1),
        SKColor(red: 0.35, green: 0.85, blue: 1.00, alpha: 1),
        SKColor(red: 0.55, green: 1.00, blue: 0.45, alpha: 1),
        SKColor(red: 0.95, green: 0.45, blue: 1.00, alpha: 1),
        SKColor(red: 1.00, green: 0.65, blue: 0.20, alpha: 1)
    ]

    /// Plays one fireworks shot at `origin` (launch foot). Returns immediately; cleans up when finished.
    @discardableResult
    static func play(
        in parent: SKNode,
        at origin: CGPoint,
        config: FireworksConfig = .default
    ) -> SKNode {
        let container = SKNode()
        container.name = "fireworks"
        container.position = origin
        container.zPosition = 100
        parent.addChild(container)

        let launchDuration = FireworksRandom.jitteredLaunchDuration(base: config.launchDuration)
        let driftX = FireworksRandom.launchDriftX(jitter: config.launchHorizontalJitter)
        let apexInParent = CGPoint(
            x: origin.x + driftX,
            y: origin.y + config.launchHeight
        )

        let rocket = makeRocketEmitter(config: config)
        container.addChild(rocket)

        let ascend = SKAction.move(to: apexInParent, duration: launchDuration).byEasingOut()
        let explode = SKAction.run { [weak container] in
            guard let container else { return }
            rocket.particleBirthRate = 0
            rocket.numParticlesToEmit = 0
            // Container already sits at the apex; burst in local space.
            spawnBurst(in: container, at: .zero, config: config)
            rocket.run(.sequence([
                .wait(forDuration: TimeInterval(config.rocketParticleLifetime)),
                .removeFromParent()
            ]))
        }
        let waitCleanup = SKAction.wait(forDuration: config.maxBurstParticleLifetime + config.cleanupMargin)
        let cleanup = SKAction.removeFromParent()

        container.run(.sequence([ascend, explode, waitCleanup, cleanup]))
        return container
    }

    // MARK: - Emitters

    private static func makeRocketEmitter(config: FireworksConfig) -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.name = "fireworks-rocket"
        emitter.particleTexture = SKTexture(imageNamed: "lightburst")
        emitter.particleBlendMode = .add
        emitter.particleBirthRate = config.rocketBirthRate
        emitter.numParticlesToEmit = 0
        emitter.particleLifetime = config.rocketParticleLifetime
        emitter.particleLifetimeRange = 0.1
        emitter.particleSpeed = config.rocketParticleSpeed
        emitter.particleSpeedRange = 15
        // Point downward relative to travel so the trail follows the rocket.
        emitter.emissionAngle = -.pi / 2
        emitter.emissionAngleRange = .pi / 10
        emitter.particleScale = 0.06
        emitter.particleScaleRange = 0.03
        emitter.particleAlpha = 0.9
        emitter.particleAlphaSpeed = -2.2
        emitter.particleColor = SKColor(red: 1, green: 0.9, blue: 0.7, alpha: 1)
        emitter.particleColorBlendFactor = 1
        emitter.yAcceleration = -40
        emitter.zPosition = 1
        return emitter
    }

    private static func spawnBurst(in container: SKNode, at position: CGPoint, config: FireworksConfig) {
        let flash = SKSpriteNode(imageNamed: "lightburst")
        flash.position = position
        flash.setScale(0.35)
        flash.alpha = 0.95
        flash.blendMode = .add
        flash.zPosition = 2
        container.addChild(flash)
        flash.run(.sequence([
            .group([
                SKAction.scale(to: 1.1, duration: 0.18).byEasingOut(),
                .fadeOut(withDuration: 0.22)
            ]),
            .removeFromParent()
        ]))

        for _ in 0..<config.burstEmitterCount {
            let color = palette[FireworksRandom.colorIndex(count: palette.count)]
            let burst = makeBurstEmitter(color: color, config: config)
            burst.position = position
            container.addChild(burst)
        }
    }

    private static func makeBurstEmitter(color: SKColor, config: FireworksConfig) -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.name = "fireworks-burst"
        emitter.particleTexture = SKTexture(imageNamed: "lightburst")
        emitter.particleBlendMode = .add
        emitter.particleBirthRate = CGFloat(config.burstParticleCount) * 40
        emitter.numParticlesToEmit = config.burstParticleCount
        emitter.particleLifetime = config.burstParticleLifetime
        emitter.particleLifetimeRange = config.burstParticleLifetimeRange
        emitter.particleSpeed = config.burstParticleSpeed
        emitter.particleSpeedRange = config.burstParticleSpeedRange
        emitter.emissionAngle = 0
        emitter.emissionAngleRange = FireworksRandom.fullCircleEmissionAngleRange
        emitter.yAcceleration = config.gravityY
        emitter.particleScale = config.burstParticleScale
        emitter.particleScaleRange = config.burstParticleScaleRange
        emitter.particleScaleSpeed = -0.04
        emitter.particleColor = color
        emitter.particleColorBlendFactor = 1
        emitter.particleColorBlendFactorRange = 0.15
        // Bright → dim flicker via alpha keyframes; final key fades out.
        emitter.particleAlphaSequence = SKKeyframeSequence(keyframeValues: [
            1.0, 0.55, 1.0, 0.4, 0.0
        ], times: [
            0.0, 0.2, 0.4, 0.7, 1.0
        ])
        emitter.particleColorSequence = SKKeyframeSequence(keyframeValues: [
            color,
            color.withBrightnessFactor(1.15),
            color,
            color.withBrightnessFactor(0.55)
        ], times: [
            0.0, 0.25, 0.55, 1.0
        ])
        emitter.zPosition = 3
        return emitter
    }
}

private extension SKColor {
    func withBrightnessFactor(_ factor: CGFloat) -> SKColor {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        usingColorSpace(.sRGB)?.getRed(&r, green: &g, blue: &b, alpha: &a)
        return SKColor(
            red: min(1, max(0, r * factor)),
            green: min(1, max(0, g * factor)),
            blue: min(1, max(0, b * factor)),
            alpha: a
        )
    }
}
