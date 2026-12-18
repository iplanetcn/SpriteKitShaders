//
//  FluidParticleFactory.swift
//  SpriteKitShaders
//
//  Soft white beads + physics bodies (LiquidKit particle factory pattern).
//

import AppKit
import SpriteKit

enum FluidParticleFactory {
    private static var textureCache: [String: SKTexture] = [:]

    static func makeParticle(radius: CGFloat, config: LiquidConfig) -> SKSpriteNode {
        let texture = softCircleTexture(radius: radius)
        let node = SKSpriteNode(texture: texture, size: CGSize(width: radius * 2, height: radius * 2))
        node.name = "fluid.particle"
        node.zPosition = 1
        node.blendMode = .alpha

        let body = SKPhysicsBody(circleOfRadius: radius * 0.92)
        body.isDynamic = true
        body.affectedByGravity = true
        body.allowsRotation = false
        body.friction = 0.02
        body.restitution = LiquidPhysics.restitution(viscosity: config.viscosity)
        body.linearDamping = LiquidPhysics.linearDamping(viscosity: config.viscosity)
        body.angularDamping = 1
        body.density = 1.15
        body.usesPreciseCollisionDetection = true
        body.categoryBitMask = LiquidPhysicsCategory.fluid
        body.collisionBitMask =
            LiquidPhysicsCategory.fluid
            | LiquidPhysicsCategory.cupWall
            | LiquidPhysicsCategory.cupLid
            | LiquidPhysicsCategory.ground
        body.contactTestBitMask = LiquidPhysicsCategory.ground
        node.physicsBody = body
        return node
    }

    static func applyDynamics(_ node: SKNode, config: LiquidConfig) {
        guard let body = node.physicsBody else { return }
        body.linearDamping = LiquidPhysics.linearDamping(viscosity: config.viscosity)
        body.restitution = LiquidPhysics.restitution(viscosity: config.viscosity)
    }

    private static func softCircleTexture(radius: CGFloat) -> SKTexture {
        let key = String(format: "%.1f", radius)
        if let cached = textureCache[key] { return cached }

        let size = max(4, ceil(radius * 2))
        let image = NSImage(size: NSSize(width: size, height: size))
        image.lockFocus()
        if let context = NSGraphicsContext.current?.cgContext {
            context.clear(CGRect(x: 0, y: 0, width: size, height: size))
            let colors = [
                NSColor.white.cgColor,
                NSColor.white.withAlphaComponent(0.85).cgColor,
                NSColor.white.withAlphaComponent(0).cgColor
            ] as CFArray
            let locations: [CGFloat] = [0, 0.55, 1]
            if let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: colors,
                locations: locations
            ) {
                let center = CGPoint(x: size * 0.5, y: size * 0.5)
                context.drawRadialGradient(
                    gradient,
                    startCenter: center,
                    startRadius: 0,
                    endCenter: center,
                    endRadius: size * 0.5,
                    options: [.drawsAfterEndLocation]
                )
            }
        }
        image.unlockFocus()

        let texture = SKTexture(image: image)
        texture.filteringMode = .linear
        textureCache[key] = texture
        return texture
    }
}
