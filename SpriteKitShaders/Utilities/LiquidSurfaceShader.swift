//
//  LiquidSurfaceShader.swift
//  SpriteKitShaders
//

import SpriteKit

/// Factory for per-cup liquid surface shaders (uniforms must not be shared across cups).
enum LiquidSurfaceShader {
    static func makeShader() -> SKShader {
        let shader = SKShader(fileNamed: "liquidSurfaceShader")
            ?? SKShader(source: fallbackSource)
        shader.uniforms = [
            SKUniform(name: "u_fillLevel", float: 0.5),
            SKUniform(name: "u_waveAmp", float: 0.018),
            SKUniform(name: "u_waveFreq", float: 10),
            SKUniform(name: "u_surfaceOffset", float: 0),
            SKUniform(name: "u_colorR", float: 0.22),
            SKUniform(name: "u_colorG", float: 0.55),
            SKUniform(name: "u_colorB", float: 0.92),
            SKUniform(name: "u_alpha", float: 0.78),
            SKUniform(name: "u_highlight", float: 0.55)
        ]
        return shader
    }

    static func apply(
        _ shader: SKShader,
        fillLevel: CGFloat,
        surfaceOffset: CGFloat,
        config: LiquidConfig
    ) {
        shader.uniformNamed("u_fillLevel")?.floatValue = Float(LiquidPhysics.clampedFill(fillLevel))
        shader.uniformNamed("u_waveAmp")?.floatValue = Float(config.waveAmplitude)
        shader.uniformNamed("u_waveFreq")?.floatValue = Float(config.waveFrequency)
        shader.uniformNamed("u_surfaceOffset")?.floatValue = Float(surfaceOffset)
        shader.uniformNamed("u_colorR")?.floatValue = Float(config.colorRed)
        shader.uniformNamed("u_colorG")?.floatValue = Float(config.colorGreen)
        shader.uniformNamed("u_colorB")?.floatValue = Float(config.colorBlue)
        shader.uniformNamed("u_alpha")?.floatValue = Float(config.transparency)
        shader.uniformNamed("u_highlight")?.floatValue = Float(config.highlightStrength)
    }

    /// Minimal opaque fallback if the `.fsh` file is missing from the bundle.
    private static let fallbackSource = """
    void main() {
        float fill = u_fillLevel;
        float y = v_tex_coord.y;
        if (y > fill) {
            gl_FragColor = vec4(0.0);
        } else {
            gl_FragColor = vec4(u_colorR, u_colorG, u_colorB, u_alpha) * v_color_mix;
        }
    }
    """
}
