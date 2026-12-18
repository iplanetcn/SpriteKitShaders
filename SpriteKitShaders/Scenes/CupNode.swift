//
//  CupNode.swift
//  SpriteKitShaders
//

import SpriteKit

/// Glass cup with open-top edge collision and a tilt-gated rim lid.
final class CupNode: SKNode {
    let cupSize: CGSize
    let innerSize: CGSize

    private let glassNode: SKShapeNode
    private let wallNode: SKNode
    private let lidNode: SKNode
    private let interiorPath: CGPath

    private var lastWorldPosition: CGPoint = .zero
    private var lastVelocity: CGVector = .zero

    init(size: CGSize) {
        self.cupSize = size
        self.innerSize = CGSize(width: size.width * 0.72, height: size.height * 0.78)
        self.interiorPath = CupNode.makeInteriorPath(size: size)

        glassNode = SKShapeNode(path: CupNode.makeGlassPath(size: size))
        glassNode.strokeColor = SKColor(white: 0.95, alpha: 0.95)
        glassNode.fillColor = SKColor(white: 1.0, alpha: 0.05)
        glassNode.lineWidth = 2.5
        glassNode.glowWidth = 0.5
        glassNode.zPosition = 5
        glassNode.isAntialiased = true

        wallNode = SKNode()
        wallNode.name = "cup.wall"
        let wallBody = SKPhysicsBody(edgeChainFrom: CupNode.makeWallPath(size: size))
        wallBody.isDynamic = false
        wallBody.friction = 0.05
        wallBody.restitution = 0.05
        wallBody.categoryBitMask = LiquidPhysicsCategory.cupWall
        wallBody.collisionBitMask = LiquidPhysicsCategory.fluid
        wallNode.physicsBody = wallBody

        lidNode = SKNode()
        lidNode.name = "cup.lid"
        lidNode.position = CGPoint(x: 0, y: size.height * 0.42)
        let lidWidth = size.width * 0.92
        let lidPath = CGMutablePath()
        lidPath.move(to: CGPoint(x: -lidWidth * 0.5, y: 0))
        lidPath.addLine(to: CGPoint(x: lidWidth * 0.5, y: 0))
        let lidBody = SKPhysicsBody(edgeChainFrom: lidPath)
        lidBody.isDynamic = false
        lidBody.friction = 0.02
        lidBody.restitution = 0.0
        lidBody.categoryBitMask = LiquidPhysicsCategory.cupLid
        lidBody.collisionBitMask = LiquidPhysicsCategory.fluid
        lidNode.physicsBody = lidBody

        super.init()

        addChild(glassNode)
        addChild(wallNode)
        addChild(lidNode)
        name = "cup"
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public

    func updateLid(overflowThreshold: CGFloat) {
        let closed = LiquidPhysics.isLidClosed(tiltRadians: zRotation, overflowThreshold: overflowThreshold)
        lidNode.physicsBody?.categoryBitMask = closed ? LiquidPhysicsCategory.cupLid : 0
        lidNode.physicsBody?.collisionBitMask = closed ? LiquidPhysicsCategory.fluid : 0
    }

    /// Scene-space point inside the cup’s liquid volume (ignores lid).
    func containsFluidPoint(_ scenePoint: CGPoint) -> Bool {
        guard let scene else { return false }
        let local = convert(scenePoint, from: scene)
        return interiorPath.contains(local, using: .winding, transform: .identity)
    }

    func rimPointInScene() -> CGPoint {
        let local = CGPoint(x: 0, y: cupSize.height * 0.42)
        return scene.map { convert(local, to: $0) } ?? position
    }

    func localSpawnPoints(count: Int, particleRadius: CGFloat) -> [CGPoint] {
        LiquidPhysics.spawnPositions(
            count: count,
            innerWidth: innerSize.width,
            innerHeight: innerSize.height,
            particleRadius: particleRadius
        )
    }

    /// Tracks cup motion for disturbance impulses; returns world-space acceleration.
    func sampleAcceleration(deltaTime: CGFloat) -> CGFloat {
        let dt = max(1.0 / 120.0, deltaTime)
        let world = scene.map { convert(.zero, to: $0) } ?? position
        let vx = (world.x - lastWorldPosition.x) / dt
        let vy = (world.y - lastWorldPosition.y) / dt
        let ax = (vx - lastVelocity.dx) / dt
        let ay = (vy - lastVelocity.dy) / dt
        lastWorldPosition = world
        lastVelocity = CGVector(dx: vx, dy: vy)
        return (ax * ax + ay * ay).squareRoot()
    }

    func resetMotionBaseline() {
        lastWorldPosition = scene.map { convert(.zero, to: $0) } ?? position
        lastVelocity = .zero
    }

    func hitTest(scenePoint: CGPoint) -> Bool {
        guard let scene else { return false }
        let local = convert(scenePoint, from: scene)
        let halfW = cupSize.width * 0.55
        let halfH = cupSize.height * 0.55
        return abs(local.x) <= halfW && abs(local.y) <= halfH
    }

    // MARK: - Geometry

    private static func makeGlassPath(size: CGSize) -> CGPath {
        let w = size.width
        let h = size.height
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -w * 0.38, y: -h * 0.42))
        path.addLine(to: CGPoint(x: w * 0.38, y: -h * 0.42))
        path.addLine(to: CGPoint(x: w * 0.48, y: h * 0.42))
        path.addLine(to: CGPoint(x: -w * 0.48, y: h * 0.42))
        path.closeSubpath()
        return path
    }

    /// Open-top wall: bottom + sides (no lid segment).
    private static func makeWallPath(size: CGSize) -> CGPath {
        let w = size.width
        let h = size.height
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -w * 0.48, y: h * 0.42))
        path.addLine(to: CGPoint(x: -w * 0.38, y: -h * 0.42))
        path.addLine(to: CGPoint(x: w * 0.38, y: -h * 0.42))
        path.addLine(to: CGPoint(x: w * 0.48, y: h * 0.42))
        return path
    }

    private static func makeInteriorPath(size: CGSize) -> CGPath {
        let w = size.width
        let h = size.height
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -w * 0.34, y: -h * 0.40))
        path.addLine(to: CGPoint(x: w * 0.34, y: -h * 0.40))
        path.addLine(to: CGPoint(x: w * 0.44, y: h * 0.40))
        path.addLine(to: CGPoint(x: -w * 0.44, y: h * 0.40))
        path.closeSubpath()
        return path
    }
}
