//
//  FireworksInspectorView.swift
//  SpriteKitShaders
//

import SwiftUI

/// Inspector form for live `FireworksConfig` tuning.
struct FireworksInspectorView: View {
    @Binding var config: FireworksConfig

    var body: some View {
        Form {
            Section("Auto Launch") {
                Toggle("Auto Launch", isOn: $config.autoLaunchEnabled)
                intSlider("Random Count", value: $config.autoLaunchRandomCount, in: 1...8)
                    .disabled(!config.autoLaunchEnabled)
                    .opacity(config.autoLaunchEnabled ? 1 : 0.45)
                slider("Interval", value: $config.autoLaunchInterval, in: 0.8...5.0, step: 0.1, format: "%.1fs")
                    .disabled(!config.autoLaunchEnabled)
                    .opacity(config.autoLaunchEnabled ? 1 : 0.45)
            }

            Section("Launch") {
                slider("Duration", value: $config.launchDuration, in: 0.35...1.8, step: 0.05, format: "%.2fs")
                slider("Height", value: $config.launchHeight, in: 120...420, step: 5, format: "%.0f")
                slider("Drift", value: $config.launchHorizontalJitter, in: 0...120, step: 1, format: "%.0f")
                slider("Trail birth", value: $config.rocketBirthRate, in: 20...200, step: 5, format: "%.0f")
                slider("Trail life", value: $config.rocketParticleLifetime, in: 0.1...1.0, step: 0.05, format: "%.2fs")
                slider("Trail speed", value: $config.rocketParticleSpeed, in: 10...120, step: 5, format: "%.0f")
            }

            Section("Burst") {
                intSlider("Particles / color", value: $config.burstParticleCount, in: 10...120)
                intSlider("Color emitters", value: $config.burstEmitterCount, in: 1...8)
                slider("Speed", value: $config.burstParticleSpeed, in: 60...360, step: 5, format: "%.0f")
                slider("Speed range", value: $config.burstParticleSpeedRange, in: 0...150, step: 5, format: "%.0f")
                slider("Lifetime", value: $config.burstParticleLifetime, in: 0.4...3.0, step: 0.05, format: "%.2fs")
                slider("Life range", value: $config.burstParticleLifetimeRange, in: 0...1.2, step: 0.05, format: "%.2fs")
                slider("Scale", value: $config.burstParticleScale, in: 0.04...0.35, step: 0.01, format: "%.2f")
                slider("Scale range", value: $config.burstParticleScaleRange, in: 0...0.2, step: 0.01, format: "%.2f")
            }

            Section("Physics & Cleanup") {
                slider("Gravity", value: $config.gravityMagnitude, in: 40...500, step: 10, format: "%.0f")
                slider("Cleanup margin", value: $config.cleanupMargin, in: 0...1.0, step: 0.05, format: "%.2fs")
            }

            Section("Spark Shader") {
                Toggle("Enable Shader", isOn: $config.shaderEnabled)
                Group {
                    slider("Hue shift", value: $config.shaderHueShift, in: -1.2...1.2, step: 0.05, format: "%.2f")
                    slider("Hue range", value: $config.shaderHueRange, in: 0...1.5, step: 0.05, format: "%.2f")
                    slider("Flicker", value: $config.shaderFlickerStrength, in: 0...1.5, step: 0.05, format: "%.2f")
                    slider("Warp", value: $config.shaderWarpStrength, in: 0...0.05, step: 0.001, format: "%.3f")
                    slider("Flicker speed", value: $config.shaderFlickerSpeed, in: 2...40, step: 1, format: "%.0f")
                    slider("Warp speed", value: $config.shaderWarpSpeed, in: 0.2...4.0, step: 0.1, format: "%.1f")
                }
                .disabled(!config.shaderEnabled)
                .opacity(config.shaderEnabled ? 1 : 0.45)
            }

            Section {
                Button("Reset Defaults") {
                    config = .default
                }
            }
        }
        .formStyle(.grouped)
        .padding(.top, 4)
    }

    private func slider(
        _ title: String,
        value: Binding<CGFloat>,
        in range: ClosedRange<CGFloat>,
        step: CGFloat,
        format: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: format, value.wrappedValue))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Slider(value: value, in: range, step: step)
        }
    }

    private func slider(
        _ title: String,
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        step: Double,
        format: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: format, value.wrappedValue))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Slider(value: value, in: range, step: step)
        }
    }

    private func intSlider(
        _ title: String,
        value: Binding<Int>,
        in range: ClosedRange<Int>
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                Spacer()
                Text("\(value.wrappedValue)")
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Slider(
                value: Binding(
                    get: { Double(value.wrappedValue) },
                    set: { value.wrappedValue = Int($0.rounded()) }
                ),
                in: Double(range.lowerBound)...Double(range.upperBound),
                step: 1
            )
        }
    }
}

#Preview {
    FireworksInspectorPreviewHost()
}

private struct FireworksInspectorPreviewHost: View {
    @State private var config = FireworksConfig.default

    var body: some View {
        FireworksInspectorView(config: $config)
            .frame(width: 280, height: 640)
    }
}
