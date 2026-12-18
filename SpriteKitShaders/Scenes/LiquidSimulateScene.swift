//
//  LiquidSimulateScene.swift
//  SpriteKitShaders
//
//  Particle + metaball fluid (LiquidKit / Magnum-inspired) with pourable cups.
//

import SpriteKit

/// Interactive two-cup liquid demo using physics particles and metaball rendering.
final class LiquidSimulateScene: SKScene {

    private(set) var config: LiquidConfig = .default
    var onFillLevelsChanged: ((CGFloat, CGFloat) -> Void)?

    private var leftCup: CupNode!
    private var rightCup: CupNode!
    private var fluidLayer: SKEffectNode!
    private var metaballFilter = LiquidMetaballFilter()
    private var hintLabel: SKLabelNode!

    private var draggedCup: CupNode?
    private var dragOffset: CGPoint = .zero
    private var isTilting = false

    private var lastFillSyncLeft: CGFloat = -1
    private var lastFillSyncRight: CGFloat = -1
    private var previousUpdateTime: TimeInterval?
    private var disturbancePhase: CGFloat = 0

    private static let cupSize = CGSize(width: 130, height: 170)
    private static let maxTilt: CGFloat = .pi / 2.2

    // MARK: - Factory

    static func makeDemoScene(size: CGSize = DemoConfig.size) -> LiquidSimulateScene {
        let scene = LiquidSimulateScene(size: size)
        scene.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        scene.backgroundColor = SKColor(red: 0.10, green: 0.12, blue: 0.16, alpha: 1)
        scene.scaleMode = .aspectFit
        return scene
    }

    // MARK: - Init

    override init(size: CGSize) {
        super.init(size: size)
        physicsWorld.gravity = CGVector(dx: 0, dy: -9.8 * 120)
        physicsWorld.speed = 1
        buildScene()
        rebuildAllParticles()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Config

    func applyConfig(_ config: LiquidConfig) {
        let previous = self.config
        self.config = config
        metaballFilter.apply(config: config)
        fluidLayer.filter = metaballFilter

        let budgetChanged =
            config.maxParticlesPerCup != previous.maxParticlesPerCup
            || abs(config.particleRadius - previous.particleRadius) > 0.01

        if budgetChanged {
            rebuildAllParticles()
        } else {
            reconcileParticles(in: leftCup, targetFill: config.leftFillLevel)
            reconcileParticles(in: rightCup, targetFill: config.rightFillLevel)
            for child in fluidLayer.children {
                FluidParticleFactory.applyDynamics(child, config: config)
            }
        }

        leftCup.updateLid(overflowThreshold: config.overflowThreshold)
        rightCup.updateLid(overflowThreshold: config.overflowThreshold)
    }

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        leftCup.resetMotionBaseline()
        rightCup.resetMotionBaseline()
    }

    override func update(_ currentTime: TimeInterval) {
        super.update(currentTime)
        let dt = CGFloat(min(1.0 / 30.0, deltaTime(currentTime)))

        leftCup.updateLid(overflowThreshold: config.overflowThreshold)
        rightCup.updateLid(overflowThreshold: config.overflowThreshold)

        applyDisturbance(to: leftCup, deltaTime: dt)
        applyDisturbance(to: rightCup, deltaTime: dt)
        applyPourGuidance(deltaTime: dt)
        cullEscapedParticles()
        syncFillLevelsIfNeeded()
    }

    // MARK: - Input

    override func mouseDown(with event: NSEvent) {
        super.mouseDown(with: event)
        beginDrag(at: event.location(in: self), optionTilting: event.modifierFlags.contains(.option))
    }

    override func mouseDragged(with event: NSEvent) {
        super.mouseDragged(with: event)
        continueDrag(at: event.location(in: self), optionTilting: event.modifierFlags.contains(.option))
    }

    override func mouseUp(with event: NSEvent) {
        super.mouseUp(with: event)
        endDrag()
    }

    // MARK: - Private — build

    private func buildScene() {
        let table = SKSpriteNode(
            color: SKColor(red: 0.16, green: 0.18, blue: 0.22, alpha: 1),
            size: CGSize(width: size.width, height: 70)
        )
        table.position = CGPoint(x: 0, y: -size.height * 0.40)
        table.zPosition = -8
        addChild(table)

        let ground = SKNode()
        ground.position = CGPoint(x: 0, y: -size.height * 0.46)
        let groundBody = SKPhysicsBody(edgeFrom: CGPoint(x: -size.width, y: 0), to: CGPoint(x: size.width, y: 0))
        groundBody.categoryBitMask = LiquidPhysicsCategory.ground
        groundBody.collisionBitMask = LiquidPhysicsCategory.fluid
        ground.physicsBody = groundBody
        addChild(ground)

        fluidLayer = SKEffectNode()
        fluidLayer.zPosition = 2
        fluidLayer.shouldEnableEffects = true
        fluidLayer.shouldCenterFilter = true
        fluidLayer.shouldRasterize = false
        metaballFilter.apply(config: config)
        fluidLayer.filter = metaballFilter
        addChild(fluidLayer)

        leftCup = CupNode(size: Self.cupSize)
        leftCup.position = CGPoint(x: -190, y: -30)
        leftCup.name = "cup.left"
        leftCup.zPosition = 4
        addChild(leftCup)

        rightCup = CupNode(size: Self.cupSize)
        rightCup.position = CGPoint(x: 190, y: -30)
        rightCup.name = "cup.right"
        rightCup.zPosition = 4
        addChild(rightCup)

        leftCup.updateLid(overflowThreshold: config.overflowThreshold)
        rightCup.updateLid(overflowThreshold: config.overflowThreshold)

        hintLabel = SKLabelNode(text: "Drag move · ⌥-tilt to pour · particle metaball fluid")
        hintLabel.fontName = "HelveticaNeue"
        hintLabel.fontSize = 14
        hintLabel.fontColor = SKColor(white: 0.78, alpha: 0.9)
        hintLabel.position = CGPoint(x: 0, y: -size.height * 0.455)
        hintLabel.zPosition = 20
        addChild(hintLabel)
    }

    // MARK: - Private — particles

    private func rebuildAllParticles() {
        fluidLayer.removeAllChildren()
        spawnParticles(in: leftCup, fill: config.leftFillLevel)
        spawnParticles(in: rightCup, fill: config.rightFillLevel)
        lastFillSyncLeft = config.leftFillLevel
        lastFillSyncRight = config.rightFillLevel
    }

    private func spawnParticles(in cup: CupNode, fill: CGFloat) {
        let count = LiquidPhysics.particleCount(fillLevel: fill, maxParticles: config.maxParticlesPerCup)
        addParticles(count: count, in: cup)
    }

    private func reconcileParticles(in cup: CupNode, targetFill: CGFloat) {
        let target = LiquidPhysics.particleCount(fillLevel: targetFill, maxParticles: config.maxParticlesPerCup)
        let inside = particleNodes().filter { cup.containsFluidPoint($0.position) }
        if inside.count < target {
            addParticles(count: target - inside.count, in: cup)
        } else if inside.count > target {
            let removeCount = inside.count - target
            for node in inside.suffix(removeCount) {
                node.removeFromParent()
            }
        }
    }

    private func addParticles(count: Int, in cup: CupNode) {
        guard count > 0 else { return }
        let locals = cup.localSpawnPoints(count: count, particleRadius: config.particleRadius)
        for local in locals {
            let particle = FluidParticleFactory.makeParticle(radius: config.particleRadius, config: config)
            particle.position = cup.convert(local, to: self)
            fluidLayer.addChild(particle)
        }
    }

    private func particleNodes() -> [SKNode] {
        fluidLayer.children.filter { $0.name == "fluid.particle" }
    }

    private func fill(for cup: CupNode) -> CGFloat {
        let inside = particleNodes().filter { cup.containsFluidPoint($0.position) }.count
        return LiquidPhysics.fillLevel(particleCount: inside, maxParticles: config.maxParticlesPerCup)
    }

    // MARK: - Private — dynamics

    private func applyDisturbance(to cup: CupNode, deltaTime: CGFloat) {
        let accel = cup.sampleAcceleration(deltaTime: deltaTime)
        let impulse = LiquidPhysics.disturbanceImpulse(
            acceleration: accel,
            waveAmplitude: config.waveAmplitude,
            waveFrequency: config.waveFrequency,
            deltaTime: deltaTime
        )
        guard impulse > 0.002 else { return }

        disturbancePhase += config.waveFrequency * deltaTime
        let dir: CGFloat = sin(disturbancePhase) >= 0 ? 1 : -1
        for particle in particleNodes() where cup.containsFluidPoint(particle.position) {
            particle.physicsBody?.applyImpulse(
                CGVector(dx: dir * impulse * 0.35, dy: impulse * 0.15)
            )
        }
    }

    private func applyPourGuidance(deltaTime: CGFloat) {
        let pairs: [(CupNode, CupNode)] = [(leftCup, rightCup), (rightCup, leftCup)]
        for (source, target) in pairs {
            guard !LiquidPhysics.isLidClosed(
                tiltRadians: source.zRotation,
                overflowThreshold: config.overflowThreshold
            ) else { continue }

            guard let guidance = LiquidPhysics.pourGuidance(
                from: source.position,
                sourceTilt: source.zRotation,
                to: target.position,
                proximity: config.pourProximity
            ) else { continue }

            let forceScale = config.pourSpeed * 420 * deltaTime
            let rim = source.rimPointInScene()
            for particle in particleNodes() {
                let d = particle.position.distance(to: rim)
                guard d < 70, source.containsFluidPoint(particle.position) || d < 36 else { continue }
                particle.physicsBody?.applyForce(
                    CGVector(dx: guidance.dx * forceScale, dy: guidance.dy * forceScale + forceScale * 0.15)
                )
            }
        }
    }

    private func cullEscapedParticles() {
        let bound = size.height * 0.55
        for particle in particleNodes() {
            if particle.position.y < -bound || abs(particle.position.x) > size.width * 0.55 {
                particle.removeFromParent()
            }
        }
    }

    private func syncFillLevelsIfNeeded() {
        let left = fill(for: leftCup)
        let right = fill(for: rightCup)
        guard abs(left - lastFillSyncLeft) > 0.01 || abs(right - lastFillSyncRight) > 0.01 else {
            return
        }
        lastFillSyncLeft = left
        lastFillSyncRight = right
        onFillLevelsChanged?(left, right)
    }

    // MARK: - Private — drag

    private func beginDrag(at point: CGPoint, optionTilting: Bool) {
        let cup = [leftCup!, rightCup!].first { $0.hitTest(scenePoint: point) }
        draggedCup = cup
        isTilting = optionTilting
        guard let cup else { return }
        dragOffset = CGPoint(x: cup.position.x - point.x, y: cup.position.y - point.y)
        cup.zPosition = 12
        cup.resetMotionBaseline()
    }

    private func continueDrag(at point: CGPoint, optionTilting: Bool) {
        guard let cup = draggedCup else { return }
        isTilting = optionTilting
        if isTilting {
            let dx = point.x - cup.position.x
            cup.zRotation = max(-Self.maxTilt, min(Self.maxTilt, -dx / 130))
            cup.updateLid(overflowThreshold: config.overflowThreshold)
        } else {
            cup.position = clampCupPosition(
                CGPoint(x: point.x + dragOffset.x, y: point.y + dragOffset.y)
            )
        }
    }

    private func endDrag() {
        draggedCup?.zPosition = 4
        draggedCup = nil
        isTilting = false
    }

    private func clampCupPosition(_ point: CGPoint) -> CGPoint {
        let marginX = size.width * 0.40
        let marginY = size.height * 0.30
        return CGPoint(
            x: max(-marginX, min(marginX, point.x)),
            y: max(-marginY, min(marginY, point.y))
        )
    }

    private func deltaTime(_ currentTime: TimeInterval) -> TimeInterval {
        defer { previousUpdateTime = currentTime }
        guard let previousUpdateTime else { return 1.0 / 60.0 }
        let dt = currentTime - previousUpdateTime
        return dt > 0 ? dt : 1.0 / 60.0
    }
}
