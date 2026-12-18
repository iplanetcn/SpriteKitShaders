//
//  CupNode.swift
//  SpriteKitShaders
//

import SpriteKit

/// A draggable glass cup with shaded liquid fill.
final class CupNode: SKNode {
    let cupSize: CGSize
    private let glassNode: SKShapeNode
    private let waterNode: SKSpriteNode
    private let liquidShader: SKShader

    private(set) var fillLevel: CGFloat
    private(set) var surfaceOffset: CGFloat = 0
    private(set) var surfaceVelocity: CGFloat = 0

    private var lastWorldPosition: CGPoint = .zero
    private var lastHorizontalVelocity: CGFloat = 0

    init(size: CGSize, fillLevel: CGFloat) {
        self.cupSize = size
        self.fillLevel = LiquidPhysics.clampedFill(fillLevel)
        self.liquidShader = LiquidSurfaceShader.makeShader()

        let path = CupNode.makeGlassPath(size: size)
        glassNode = SKShapeNode(path: path)
        glassNode.strokeColor = SKColor(white: 0.92, alpha: 0.9)
        glassNode.fillColor = SKColor(white: 1.0, alpha: 0.06)
        glassNode.lineWidth = 2.5
        glassNode.glowWidth = 0.4
        glassNode.zPosition = 2

        let waterSize = CGSize(width: size.width * 0.72, height: size.height * 0.78)
        waterNode = SKSpriteNode(color: .white, size: waterSize)
        waterNode.anchorPoint = CGPoint(x: 0.5, y: 0)
        waterNode.position = CGPoint(x: 0, y: -size.height * 0.42)
        waterNode.zPosition = 1
        waterNode.shader = liquidShader

        super.init()

        addChild(waterNode)
        addChild(glassNode)
        isUserInteractionEnabled = false
        name = "cup"

        LiquidSurfaceShader.apply(liquidShader, fillLevel: self.fillLevel, surfaceOffset: 0, config: .default)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public

    func setFillLevel(_ value: CGFloat) {
        fillLevel = LiquidPhysics.clampedFill(value)
    }

    func setSlosh(offset: CGFloat, velocity: CGFloat) {
        surfaceOffset = offset
        surfaceVelocity = velocity
    }

    func applyVisuals(config: LiquidConfig) {
        LiquidSurfaceShader.apply(
            liquidShader,
            fillLevel: fillLevel,
            surfaceOffset: surfaceOffset,
            config: config
        )
        waterNode.alpha = fillLevel <= 0.001 ? 0 : 1
    }

    /// Hit-test in parent/scene space using the glass bounds.
    func containsPointInScene(_ point: CGPoint, scene: SKScene) -> Bool {
        let local = convert(point, from: scene)
        let halfW = cupSize.width * 0.55
        let halfH = cupSize.height * 0.55
        return abs(local.x) <= halfW && abs(local.y) <= halfH
    }

    /// World-space rim point used for splash / pour origin (tilted).
    func pourOriginInScene() -> CGPoint {
        let localRim = CGPoint(x: 0, y: cupSize.height * 0.42)
        return scene.map { convert(localRim, to: $0) } ?? position
    }

    // MARK: - Simulation tick

    /// Advances slosh from recent motion; returns horizontal acceleration used.
    @discardableResult
    func advanceMotion(deltaTime: CGFloat, viscosity: CGFloat) -> CGFloat {
        let dt = max(1.0 / 120.0, deltaTime)
        let world = scene.map { convert(.zero, to: $0) } ?? position
        let horizontalVelocity = (world.x - lastWorldPosition.x) / dt
        let acceleration = (horizontalVelocity - lastHorizontalVelocity) / dt

        let slosh = LiquidPhysics.integrateSlosh(
            offset: surfaceOffset,
            velocity: surfaceVelocity,
            horizontalAcceleration: acceleration,
            tiltRadians: zRotation,
            viscosity: viscosity,
            deltaTime: dt
        )
        surfaceOffset = slosh.offset
        surfaceVelocity = slosh.velocity

        lastWorldPosition = world
        lastHorizontalVelocity = horizontalVelocity
        return acceleration
    }

    func resetMotionBaseline() {
        lastWorldPosition = scene.map { convert(.zero, to: $0) } ?? position
        lastHorizontalVelocity = 0
    }

    // MARK: - Geometry

    private static func makeGlassPath(size: CGSize) -> CGPath {
        let w = size.width
        let h = size.height
        let path = CGMutablePath()
        // Trapezoid cup: wider rim, narrower base.
        path.move(to: CGPoint(x: -w * 0.38, y: -h * 0.42))
        path.addLine(to: CGPoint(x: w * 0.38, y: -h * 0.42))
        path.addLine(to: CGPoint(x: w * 0.48, y: h * 0.42))
        path.addLine(to: CGPoint(x: -w * 0.48, y: h * 0.42))
        path.closeSubpath()
        return path
    }
}
