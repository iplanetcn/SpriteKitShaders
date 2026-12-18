//
//  LiquidMetaballFilter.swift
//  SpriteKitShaders
//
//  LiquidKit-style pipeline: pad → composite on black → Gaussian blur → CIColorMap threshold tint.
//

import CoreImage

/// Metaball liquid post-process for `SKEffectNode` (inspired by LiquidKit `LQKCILiquidFilter`).
final class LiquidMetaballFilter: CIFilter {
    @objc dynamic var inputImage: CIImage?

    var blurRadius: CGFloat = 22
    var liquidColor = CIColor(red: 0.22, green: 0.55, blue: 0.92, alpha: 0.82)
    /// Soft edge boost after mapping (0...1).
    var highlightStrength: CGFloat = 0.45
    /// Opaque strip length before tint begins (higher = tighter / less gooey).
    var thresholdIndex: CGFloat = 110

    private var cachedGradientKey: String = ""
    private var cachedGradient: CIImage?

    override var outputImage: CIImage? {
        guard let inputImage else { return nil }

        let pad = blurRadius + 16
        let extent = inputImage.extent.insetBy(dx: -pad, dy: -pad)

        let black = CIImage(color: CIColor(red: 0, green: 0, blue: 0, alpha: 1)).cropped(to: extent)
        let composited = inputImage.composited(over: black)

        let blurred = composited
            .clampedToExtent()
            .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: blurRadius])
            .cropped(to: extent)

        let gradient = thresholdGradient()
        let mapped = blurred.applyingFilter(
            "CIColorMap",
            parameters: ["inputGradientImage": gradient]
        )

        if highlightStrength <= 0.001 {
            return mapped
        }

        // Mild edge brightening via unsharp-ish overlay.
        let edges = mapped.applyingFilter(
            "CIEdges",
            parameters: [kCIInputIntensityKey: highlightStrength * 2.5]
        )
        return edges.applyingFilter(
            "CIAdditionCompositing",
            parameters: [kCIInputBackgroundImageKey: mapped]
        )
    }

    func apply(config: LiquidConfig) {
        blurRadius = max(4, config.blurRadius)
        highlightStrength = config.highlightStrength
        thresholdIndex = 90 + (1 - min(1, max(0.15, config.transparency))) * 50
        liquidColor = CIColor(
            red: config.colorRed,
            green: config.colorGreen,
            blue: config.colorBlue,
            alpha: config.transparency
        )
        cachedGradientKey = ""
        cachedGradient = nil
    }

    /// Transparent→tint ramp used by `CIColorMap` (LiquidKit `LQKSolidColorEffect` pattern).
    private func thresholdGradient() -> CIImage {
        let key = String(
            format: "%.3f-%.3f-%.3f-%.3f-%.1f",
            liquidColor.red, liquidColor.green, liquidColor.blue, liquidColor.alpha, thresholdIndex
        )
        if let cachedGradient, cachedGradientKey == key {
            return cachedGradient
        }

        let index = max(1, thresholdIndex)
        let width: CGFloat = 256

        let opaquePad = CIImage(color: CIColor(red: 0, green: 0, blue: 0, alpha: 1))
            .cropped(to: CGRect(x: 0, y: 0, width: index, height: 1))
        let whiteStrip = CIImage(color: CIColor(red: 1, green: 1, blue: 1, alpha: 1))
            .cropped(to: CGRect(x: 0, y: 0, width: width, height: 1))

        // Source-out: punch opaque pad from white → transparent 0..<index, white afterward.
        let baseGradient = whiteStrip.applyingFilter(
            "CISourceOutCompositing",
            parameters: [kCIInputBackgroundImageKey: opaquePad]
        )

        let colored = baseGradient.applyingFilter(
            "CIWhitePointAdjust",
            parameters: ["inputColor": liquidColor]
        ).cropped(to: CGRect(x: 0, y: 0, width: width, height: 1))

        cachedGradientKey = key
        cachedGradient = colored
        return colored
    }
}
