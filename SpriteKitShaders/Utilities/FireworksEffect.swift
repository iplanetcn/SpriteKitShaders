//
//  FireworksEffect.swift
//  SpriteKitShaders
//

import SpriteKit

/// Reusable fireworks: launch trail → multicolor shaded burst → gravity / fade → cleanup.
///
/// Sparks are `SKSpriteNode`s (not `SKEmitterNode`) so each can run `fireworkSparkShader`
/// with per-node hue/seed attributes. Trail sparks parent to the world container so they
/// are left behind as the rocket ascends.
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

    private static let sparkTexture = SKTexture(imageNamed: "lightburst")

    /// Plays one fireworks shot at `origin` (launch foot). Returns immediately; cleans up when finished.
    @discardableResult
    static func play(
        in parent: SKNode,
        at origin: CGPoint,
        config: FireworksConfig = .default
    ) -> SKNode {
        FireworkSparkShader.applyUniforms(from: config)

        let world = SKNode()
        world.name = "fireworks"
        world.zPosition = 100
        parent.addChild(world)

        let launchDuration = FireworksRandom.jitteredLaunchDuration(base: config.launchDuration)
        let driftX = FireworksRandom.launchDriftX(jitter: config.launchHorizontalJitter)
        let apex = CGPoint(
            x: origin.x + driftX,
            y: origin.y + config.launchHeight
        )

        let rocket = SKNode()
        rocket.name = "fireworks-rocket"
        rocket.position = origin
        world.addChild(rocket)
        startTrail(rocket: rocket, world: world, config: config)

        let ascend = SKAction.move(to: apex, duration: launchDuration).byEasingOut()
        let explode = SKAction.run { [weak world, weak rocket] in
            guard let world, let rocket else { return }
            let burstOrigin = rocket.position
            rocket.removeAllActions()
            rocket.removeFromParent()
            spawnBurst(in: world, at: burstOrigin, config: config)
        }
        let waitCleanup = SKAction.wait(forDuration: config.maxBurstParticleLifetime + config.cleanupMargin)
        let cleanup = SKAction.removeFromParent()

        rocket.run(.sequence([ascend, explode]))
        world.run(.sequence([
            .wait(forDuration: launchDuration + config.maxBurstParticleLifetime + config.cleanupMargin),
            cleanup
        ]))
        return world
    }

    // MARK: - Trail

    private static func startTrail(rocket: SKNode, world: SKNode, config: FireworksConfig) {
        let sparksPerSecond = min(Double(config.rocketBirthRate), 36)
        let interval = max(1.0 / max(sparksPerSecond, 1), 1.0 / 36.0)
        let trailColor = SKColor(red: 1, green: 0.9, blue: 0.7, alpha: 1)

        let spawn = SKAction.run { [weak rocket, weak world] in
            guard let rocket, let world else { return }
            let angle = -.pi / 2 + FireworksRandom.unitMapped(lower: -.pi / 14, upper: .pi / 14)
            let speed = config.rocketParticleSpeed + FireworksRandom.unitMapped(lower: -15, upper: 15)
            let lifetime = TimeInterval(
                config.rocketParticleLifetime + FireworksRandom.unitMapped(lower: -0.05, upper: 0.05)
            )
            // Parent to world at the rocket's current position so sparks stay behind.
            spawnSpark(
                in: world,
                at: rocket.position,
                color: trailColor,
                angle: angle,
                speed: max(10, speed),
                lifetime: max(0.08, lifetime),
                scale: 0.05 + FireworksRandom.unitMapped(lower: 0, upper: 0.04),
                gravityY: -40,
                config: config,
                zPosition: 1
            )
        }

        rocket.run(.repeatForever(.sequence([spawn, .wait(forDuration: interval)])))
    }

    // MARK: - Burst

    private static func spawnBurst(in container: SKNode, at position: CGPoint, config: FireworksConfig) {
        let flash = makeSparkSprite(color: .white, scale: 0.35, config: config)
        flash.position = position
        flash.alpha = 0.95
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
            for _ in 0..<config.burstParticleCount {
                let angle = FireworksRandom.unitMapped(
                    lower: 0,
                    upper: FireworksRandom.fullCircleEmissionAngleRange
                )
                let speed = config.burstParticleSpeed
                    + FireworksRandom.unitMapped(
                        lower: -config.burstParticleSpeedRange,
                        upper: config.burstParticleSpeedRange
                    )
                let lifetime = TimeInterval(
                    config.burstParticleLifetime
                        + FireworksRandom.unitMapped(
                            lower: -config.burstParticleLifetimeRange,
                            upper: config.burstParticleLifetimeRange
                        )
                )
                let scale = config.burstParticleScale
                    + FireworksRandom.unitMapped(
                        lower: -config.burstParticleScaleRange,
                        upper: config.burstParticleScaleRange
                    )
                spawnSpark(
                    in: container,
                    at: position,
                    color: color,
                    angle: angle,
                    speed: max(20, speed),
                    lifetime: max(0.25, lifetime),
                    scale: max(0.03, scale),
                    gravityY: config.gravityY,
                    config: config,
                    zPosition: 3
                )
            }
        }
    }

    // MARK: - Spark node

    private static func spawnSpark(
        in parent: SKNode,
        at position: CGPoint,
        color: SKColor,
        angle: CGFloat,
        speed: CGFloat,
        lifetime: TimeInterval,
        scale: CGFloat,
        gravityY: CGFloat,
        config: FireworksConfig,
        zPosition: CGFloat
    ) {
        let spark = makeSparkSprite(color: color, scale: scale, config: config)
        spark.position = position
        spark.zPosition = zPosition
        spark.alpha = 0.95
        parent.addChild(spark)

        let origin = position
        let velocity = CGVector(dx: cos(angle) * speed, dy: sin(angle) * speed)

        let ballistic = SKAction.customAction(withDuration: lifetime) { node, elapsed in
            let t = CGFloat(elapsed)
            node.position = CGPoint(
                x: origin.x + velocity.dx * t,
                y: origin.y + velocity.dy * t + 0.5 * gravityY * t * t
            )
        }

        let fade = SKAction.sequence([
            .fadeAlpha(to: 1.0, duration: min(0.12, lifetime * 0.15)),
            .fadeOut(withDuration: max(0.05, lifetime - min(0.12, lifetime * 0.15)))
        ])
        let shrink = SKAction.scale(to: scale * 0.2, duration: lifetime)

        spark.run(.sequence([
            .group([ballistic, fade, shrink]),
            .removeFromParent()
        ]))
    }

    private static func makeSparkSprite(color: SKColor, scale: CGFloat, config: FireworksConfig) -> SKSpriteNode {
        let spark = SKSpriteNode(texture: sparkTexture)
        spark.name = "fireworks-spark"
        spark.setScale(scale)
        spark.color = color
        spark.colorBlendFactor = 1
        spark.blendMode = .add

        if config.shaderEnabled {
            spark.shader = FireworkSparkShader.shared
            let attrs = FireworkSparkShader.attributes(hueRange: config.shaderHueRange)
            spark.setValue(SKAttributeValue(float: attrs.hue), forAttribute: FireworkSparkShader.hueAttribute)
            spark.setValue(SKAttributeValue(float: attrs.seed), forAttribute: FireworkSparkShader.seedAttribute)
        }

        return spark
    }
}
