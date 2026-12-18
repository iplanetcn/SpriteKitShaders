//
//  LiquidInspectorView.swift
//  SpriteKitShaders
//

import AppKit
import SwiftUI

/// Inspector form for live `LiquidConfig` tuning.
struct LiquidInspectorView: View {
    @Binding var config: LiquidConfig

    var body: some View {
        Form {
            Section("Fill Levels") {
                slider("Left cup", value: $config.leftFillLevel, in: 0...1, step: 0.01, format: "%.0f%%") { $0 * 100 }
                slider("Right cup", value: $config.rightFillLevel, in: 0...1, step: 0.01, format: "%.0f%%") { $0 * 100 }
            }

            Section("Surface Wave") {
                slider("Amplitude", value: $config.waveAmplitude, in: 0...0.06, step: 0.001, format: "%.3f")
                slider("Frequency", value: $config.waveFrequency, in: 1...24, step: 0.5, format: "%.1f")
            }

            Section("Appearance") {
                ColorPicker(
                    "Color",
                    selection: Binding(
                        get: { Color(nsColor: config.waterNSColor) },
                        set: { config.waterNSColor = NSColor($0) }
                    ),
                    supportsOpacity: false
                )
                slider("Transparency", value: $config.transparency, in: 0.15...1, step: 0.01, format: "%.2f")
                slider("Highlight", value: $config.highlightStrength, in: 0...1.2, step: 0.05, format: "%.2f")
            }

            Section("Dynamics") {
                slider("Viscosity", value: $config.viscosity, in: 0.4...8, step: 0.1, format: "%.1f")
                slider("Overflow θ", value: $config.overflowThreshold, in: 0.15...1.2, step: 0.01, format: "%.2f rad")
                slider("Pour speed", value: $config.pourSpeed, in: 0.05...1.2, step: 0.01, format: "%.2f /s")
                slider("Pour range", value: $config.pourProximity, in: 80...360, step: 5, format: "%.0f pt")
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
        format: String,
        display: ((CGFloat) -> CGFloat)? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: format, display?(value.wrappedValue) ?? value.wrappedValue))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Slider(value: value, in: range, step: step)
        }
    }
}

#Preview {
    LiquidInspectorPreviewHost()
}

private struct LiquidInspectorPreviewHost: View {
    @State private var config = LiquidConfig.default

    var body: some View {
        LiquidInspectorView(config: $config)
            .frame(width: 280, height: 640)
    }
}
