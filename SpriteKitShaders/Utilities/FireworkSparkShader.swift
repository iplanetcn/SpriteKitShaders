//
//  FireworkSparkShader.swift
//  SpriteKitShaders
//

import SpriteKit

/// Shared fireworks spark fragment shader (uniforms global, attributes per sprite).
enum FireworkSparkShader {
    static let hueAttribute = "a_hueShift"
    static let seedAttribute = "a_seed"

    /// One shared instance — customize sparks via attributes, tune via uniforms.
    static let shared: SKShader = makeShader()

    static func makeShader() -> SKShader {
        let shader = SKShader(fileNamed: "fireworkSparkShader")
            ?? SKShader(source: "void main() { gl_FragColor = texture2D(u_texture, v_tex_coord) * v_color_mix; }")
        shader.attributes = [
            SKAttribute(name: hueAttribute, type: .float),
            SKAttribute(name: seedAttribute, type: .float)
        ]
        shader.uniforms = [
            SKUniform(name: "u_hueShift", float: 0),
            SKUniform(name: "u_flickerStrength", float: 0.55),
            SKUniform(name: "u_warpStrength", float: 0.014),
            SKUniform(name: "u_flickerSpeed", float: 18),
            SKUniform(name: "u_warpSpeed", float: 1.5)
        ]
        return shader
    }

    static func applyUniforms(from config: FireworksConfig) {
        shared.uniformNamed("u_hueShift")?.floatValue = Float(config.shaderHueShift)
        shared.uniformNamed("u_flickerStrength")?.floatValue = Float(config.shaderFlickerStrength)
        shared.uniformNamed("u_warpStrength")?.floatValue = Float(config.shaderWarpStrength)
        shared.uniformNamed("u_flickerSpeed")?.floatValue = Float(config.shaderFlickerSpeed)
        shared.uniformNamed("u_warpSpeed")?.floatValue = Float(config.shaderWarpSpeed)
    }

    /// Per-spark attribute values derived from unit random samples.
    static func attributes(
        hueRange: CGFloat,
        unitHue: Float = Random.between0And1(),
        unitSeed: Float = Random.between0And1()
    ) -> (hue: Float, seed: Float) {
        let hue = Float((CGFloat(unitHue) - 0.5) * 2 * hueRange)
        return (hue, unitSeed)
    }
}
