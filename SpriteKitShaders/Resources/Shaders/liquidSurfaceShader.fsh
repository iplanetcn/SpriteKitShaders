//
// Liquid surface fragment shader for cup water.
// - Fill mask from bottom with a wavy free surface
// - Motion-driven surface tilt via u_surfaceOffset
// - Specular highlight band + soft transparency
// For LICENSE information please see SpriteKitShadersApp.swift.
//
// Uniforms: u_fillLevel, u_waveAmp, u_waveFreq, u_surfaceOffset,
//           u_colorR, u_colorG, u_colorB, u_alpha, u_highlight
// Built-ins: u_time, u_texture, v_tex_coord, v_color_mix
//

void main() {
    vec2 uv = v_tex_coord;

    // Free-surface height in UV Y (0 = bottom, 1 = top).
    float wave =
        sin((uv.x + u_time * 0.55) * u_waveFreq) * u_waveAmp
        + sin((uv.x * 1.7 - u_time * 0.9) * (u_waveFreq * 0.55)) * (u_waveAmp * 0.45);

    // Slosh tilts the surface: positive offset raises the left side.
    float tilt = u_surfaceOffset * (0.5 - uv.x) * 0.35;
    float surfaceY = clamp(u_fillLevel + wave + tilt, 0.0, 1.0);

    if (u_fillLevel <= 0.001 || uv.y > surfaceY + 0.002) {
        gl_FragColor = vec4(0.0);
        return;
    }

    float depth = clamp((surfaceY - uv.y) / max(surfaceY, 0.001), 0.0, 1.0);

    // Deeper water is slightly darker; near-surface keeps the tint bright.
    vec3 base = vec3(u_colorR, u_colorG, u_colorB);
    vec3 deep = base * 0.72;
    vec3 color = mix(deep, base, smoothstep(0.0, 0.55, 1.0 - depth));

    // Specular band just under the free surface.
    float band = 1.0 - smoothstep(0.0, 0.045 + u_waveAmp * 2.0, surfaceY - uv.y);
    float sparkle = 0.5 + 0.5 * sin(u_time * 6.0 + uv.x * 40.0);
    color += vec3(1.0) * band * u_highlight * (0.35 + 0.65 * sparkle);

    // Soft meniscus alpha near the rim of the water column.
    float edgeFade = smoothstep(surfaceY + 0.002, surfaceY - 0.02, uv.y);
    float alpha = u_alpha * edgeFade;
    alpha *= 0.85 + 0.15 * depth;

    // Keep a faint sample of the sprite texture for SpriteKit color-mix compatibility.
    vec4 tex = texture2D(u_texture, uv);
    vec3 lit = color * (0.85 + 0.15 * tex.rgb);
    lit *= v_color_mix.rgb;

    gl_FragColor = vec4(lit * alpha, alpha * v_color_mix.a);
}
