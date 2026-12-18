//
// Per-spark fireworks fragment shader.
// - Hue rotation (uniform base + per-spark attribute)
// - Flickering bright edge ring
// - Local UV warp for soft distortion
// For LICENSE information please see SpriteKitShadersApp.swift.
//
// Uniforms:  u_hueShift, u_flickerStrength, u_warpStrength, u_flickerSpeed, u_warpSpeed
// Attributes: a_hueShift, a_seed  (set per SKSpriteNode)
// Built-ins:  u_time, u_texture, v_tex_coord, v_color_mix
//

vec3 hueRotate(vec3 color, float angle) {
    const vec3 k = vec3(0.57735026919);
    float cosA = cos(angle);
    float sinA = sin(angle);
    return color * cosA + cross(k, color) * sinA + k * dot(k, color) * (1.0 - cosA);
}

void main() {
    float seed = a_seed;
    float hue = u_hueShift + a_hueShift;

    // Local warp — cheap sine offset of the sample coordinate.
    float warpClock = u_time * u_warpSpeed + seed * 6.2831853;
    vec2 coord = v_tex_coord;
    coord.x += cos((coord.y + warpClock) * 11.0) * u_warpStrength;
    coord.y += sin((coord.x + warpClock * 1.3) * 9.0) * u_warpStrength;
    coord = clamp(coord, 0.0, 1.0);

    vec4 tex = texture2D(u_texture, coord);
    vec4 tinted = tex * v_color_mix;

    vec3 shifted = hueRotate(tinted.rgb, hue);

    // Edge flicker: stronger near the spark rim, phase unique per particle.
    float dist = distance(v_tex_coord, vec2(0.5, 0.5));
    float edge = smoothstep(0.12, 0.52, dist);
    float flicker = 0.5 + 0.5 * sin(u_time * u_flickerSpeed + seed * 12.566);
    float edgeBoost = 1.0 + edge * u_flickerStrength * flicker;

    // Soft core keep + rim pulse; preserve alpha from texture/tint.
    vec3 lit = shifted * edgeBoost;
    float alpha = tinted.a;

    gl_FragColor = vec4(lit * alpha, alpha);
}
