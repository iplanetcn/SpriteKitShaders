//
//  LiquidSimulateScene.swift
//  SpriteKitShaders
//

import SpriteKit

/// Interactive two-cup liquid demo with shader water, slosh, splash, and pouring.
final class LiquidSimulateScene: SKScene {

    /// Live parameters from the inspector.
    private(set) var config: LiquidConfig = .default

    /// Called when pour/spill changes fill levels so the inspector can stay in sync.
    var onFillLevelsChanged: ((CGFloat, CGFloat) -> Void)?

    private var leftCup: CupNode!
    private var rightCup: CupNode!
    private var hintLabel: SKLabelNode!

    private var draggedCup: CupNode?
    private var dragOffset: CGPoint = .zero
    private var isTilting = false

    private var lastFillSyncLeft: CGFloat = -1
    private var lastFillSyncRight: CGFloat = -1

    private static let cupSize = CGSize(width: 120, height: 160)
    private static let maxTilt: CGFloat = .pi / 2.4
    private static let splashActionKeyPrefix = "liquid.splash."

    // MARK: - Factory

    static func makeDemoScene(size: CGSize = DemoConfig.size) -> LiquidSimulateScene {
        let scene = LiquidSimulateScene(size: size)
        scene.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        scene.backgroundColor = SKColor(red: 0.12, green: 0.14, blue: 0.18, alpha: 1)
        scene.scaleMode = .aspectFit
        return scene
    }

    // MARK: - Init

    override init(size: CGSize) {
        super.init(size: size)
        buildScene()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Config

    func applyConfig(_ config: LiquidConfig) {
        let previous = self.config
        self.config = config

        let leftFillChanged = abs(config.leftFillLevel - previous.leftFillLevel) > 0.0005
        let rightFillChanged = abs(config.rightFillLevel - previous.rightFillLevel) > 0.0005

        if leftFillChanged {
            leftCup.setFillLevel(config.leftFillLevel)
        }
        if rightFillChanged {
            rightCup.setFillLevel(config.rightFillLevel)
        }

        leftCup.applyVisuals(config: config)
        rightCup.applyVisuals(config: config)
    }

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        leftCup.resetMotionBaseline()
        rightCup.resetMotionBaseline()
    }

    override func update(_ currentTime: TimeInterval) {
        super.update(currentTime)

        let dt = CGFloat(min(1.0 / 30.0, lastDeltaTime(currentTime)))

        for cup in [leftCup!, rightCup!] {
            cup.advanceMotion(deltaTime: dt, viscosity: config.viscosity)
            cup.applyVisuals(config: config)
        }

        processSpill(from: leftCup, to: rightCup, deltaTime: dt)
        processSpill(from: rightCup, to: leftCup, deltaTime: dt)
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
        let table = SKSpriteNode(color: SKColor(red: 0.18, green: 0.2, blue: 0.24, alpha: 1), size: CGSize(width: size.width, height: 90))
        table.position = CGPoint(x: 0, y: -size.height * 0.38)
        table.zPosition = -5
        addChild(table)

        leftCup = CupNode(size: Self.cupSize, fillLevel: config.leftFillLevel)
        leftCup.position = CGPoint(x: -180, y: -40)
        leftCup.name = "cup.left"
        addChild(leftCup)

        rightCup = CupNode(size: Self.cupSize, fillLevel: config.rightFillLevel)
        rightCup.position = CGPoint(x: 180, y: -40)
        rightCup.name = "cup.right"
        addChild(rightCup)

        leftCup.applyVisuals(config: config)
        rightCup.applyVisuals(config: config)

        hintLabel = SKLabelNode(text: "Drag to move · ⌥-drag to tilt · pour when cups are close")
        hintLabel.fontName = "HelveticaNeue"
        hintLabel.fontSize = 14
        hintLabel.fontColor = SKColor(white: 0.78, alpha: 0.9)
        hintLabel.position = CGPoint(x: 0, y: -size.height * 0.44)
        hintLabel.zPosition = 10
        addChild(hintLabel)

        lastFillSyncLeft = leftCup.fillLevel
        lastFillSyncRight = rightCup.fillLevel
    }

    // MARK: - Private — drag

    private func beginDrag(at point: CGPoint, optionTilting: Bool) {
        let cup = hitCup(at: point)
        draggedCup = cup
        isTilting = optionTilting
        guard let cup else { return }
        dragOffset = CGPoint(x: cup.position.x - point.x, y: cup.position.y - point.y)
        cup.zPosition = 20
        cup.resetMotionBaseline()
    }

    private func continueDrag(at point: CGPoint, optionTilting: Bool) {
        guard let cup = draggedCup else { return }
        isTilting = optionTilting

        if isTilting {
            let dx = point.x - cup.position.x
            let targetTilt = max(-Self.maxTilt, min(Self.maxTilt, -dx / 140))
            cup.zRotation = targetTilt
        } else {
            let proposed = CGPoint(x: point.x + dragOffset.x, y: point.y + dragOffset.y)
            cup.position = clampCupPosition(proposed)
        }
    }

    private func endDrag() {
        draggedCup?.zPosition = 0
        draggedCup = nil
        isTilting = false
    }

    private func hitCup(at point: CGPoint) -> CupNode? {
        let candidates = [leftCup!, rightCup!]
        return candidates.first { $0.containsPointInScene(point, scene: self) }
    }

    private func clampCupPosition(_ point: CGPoint) -> CGPoint {
        let marginX = size.width * 0.42
        let marginY = size.height * 0.32
        return CGPoint(
            x: max(-marginX, min(marginX, point.x)),
            y: max(-marginY, min(marginY, point.y))
        )
    }

    // MARK: - Private — spill / pour

    private func processSpill(from source: CupNode, to target: CupNode, deltaTime: CGFloat) {
        let rate = LiquidPhysics.spillRate(
            fillLevel: source.fillLevel,
            tiltRadians: source.zRotation,
            overflowThreshold: config.overflowThreshold,
            pourSpeed: config.pourSpeed,
            viscosity: config.viscosity
        )
        guard rate > 0.0001 else { return }

        let transfers = LiquidPhysics.canPour(
            from: source.position,
            sourceTilt: source.zRotation,
            to: target.position,
            proximity: config.pourProximity
        )

        let result = LiquidPhysics.applySpill(
            sourceFill: source.fillLevel,
            targetFill: target.fillLevel,
            spillPerSecond: rate,
            transfersToTarget: transfers,
            deltaTime: deltaTime
        )

        let transferredOrLost = source.fillLevel - result.sourceFill
        source.setFillLevel(result.sourceFill)
        target.setFillLevel(result.targetFill)

        guard transferredOrLost > 0.00005 else { return }

        if transfers && result.spilled <= 0.00005 {
            spawnPourStream(from: source, to: target)
        } else {
            spawnSplash(from: source, intensity: max(result.spilled, transferredOrLost))
        }
    }

    private func syncFillLevelsIfNeeded() {
        let left = leftCup.fillLevel
        let right = rightCup.fillLevel
        guard abs(left - lastFillSyncLeft) > 0.002 || abs(right - lastFillSyncRight) > 0.002 else {
            return
        }
        lastFillSyncLeft = left
        lastFillSyncRight = right
        onFillLevelsChanged?(left, right)
    }

    // MARK: - Private — VFX

    private func spawnSplash(from cup: CupNode, intensity: CGFloat) {
        let key = Self.splashActionKeyPrefix + (cup.name ?? "cup")
        // Throttle overlapping splash bursts per cup.
        if cup.action(forKey: key) != nil { return }

        let count = min(14, max(3, Int(intensity * 80)))
        let origin = cup.pourOriginInScene()
        let tipSign: CGFloat = cup.zRotation < 0 ? 1 : -1

        for index in 0..<count {
            let drop = SKShapeNode(circleOfRadius: CGFloat.random(in: 1.5...3.5))
            drop.fillColor = SKColor(
                red: config.colorRed,
                green: config.colorGreen,
                blue: config.colorBlue,
                alpha: config.transparency
            )
            drop.strokeColor = .clear
            drop.position = origin
            drop.zPosition = 5
            addChild(drop)

            let dx = tipSign * CGFloat.random(in: 20...90) + CGFloat.random(in: -15...15)
            let dy = CGFloat.random(in: 10...70)
            let move = SKAction.moveBy(x: dx, y: dy, duration: 0.35).byEasingOut()
            let fade = SKAction.fadeOut(withDuration: 0.35)
            let fall = SKAction.moveBy(x: 0, y: -80, duration: 0.45).byEasingIn()
            drop.run(.sequence([
                .group([move, fade]),
                fall,
                .removeFromParent()
            ]))

            if index == 0 {
                cup.run(.wait(forDuration: 0.12), withKey: key)
            }
        }
    }

    private func spawnPourStream(from source: CupNode, to target: CupNode) {
        let key = "liquid.pour." + (source.name ?? "cup")
        if source.action(forKey: key) != nil { return }

        let drop = SKShapeNode(circleOfRadius: 2.2)
        drop.fillColor = SKColor(
            red: config.colorRed,
            green: config.colorGreen,
            blue: config.colorBlue,
            alpha: min(1, config.transparency + 0.1)
        )
        drop.strokeColor = .clear
        drop.position = source.pourOriginInScene()
        drop.zPosition = 4
        addChild(drop)

        let destination = target.position
        let travel = SKAction.move(to: destination, duration: 0.28).byEasingIn()
        drop.run(.sequence([travel, .fadeOut(withDuration: 0.08), .removeFromParent()]))
        source.run(.wait(forDuration: 0.07), withKey: key)
    }

    // MARK: - Private — timing

    private var previousUpdateTime: TimeInterval?

    private func lastDeltaTime(_ currentTime: TimeInterval) -> TimeInterval {
        defer { previousUpdateTime = currentTime }
        guard let previousUpdateTime else { return 1.0 / 60.0 }
        let dt = currentTime - previousUpdateTime
        return dt > 0 ? dt : 1.0 / 60.0
    }
}
