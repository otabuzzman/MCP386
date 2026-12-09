import SwiftUI

// +------------------+------------+----------+---------------+------------+----------------+
// | Style            | iPad 11"   | iPad 13" | iPhone Max/Pl | iPhone Air | iPhone Std/Pro |
// |                  | Baseline   | (1.22x)  |  (430-440pt)  |  (420pt)   |  (390-402pt)   |
// +------------------+------------+----------+---------------+------------+----------------+
// | inspectorField   |         96 |      117 |            51 |         48 |             46 |
// | memoryAddress    |         38 |       46 |            20 |         19 |             18 |
// | memoryBytes      |         34 |       41 |            18 |         17 |             16 |
// | memoryChars      |         38 |       46 |            20 |         19 |             18 |
// | mnemonic         |         28 |       34 |            15 |         14 |             13 |
// | register         |         34 |       41 |            18 |         17 |             16 |
// | registerName     |         20 |       27 |            12 |         12 |             12 |
// | registerBits     |         11 |       13 |             8 |          8 |              8 |
// | controlButton    |         34 |       41 |            18 |         17 |             16 |
// +------------------+------------+----------+---------------+------------+----------------+

struct Typography: Equatable {
    let inspectorField: CGFloat
    let memoryAddress: CGFloat
    let memoryBytes: CGFloat
    let memoryChars: CGFloat
    let mnemonic: CGFloat
    let register: CGFloat
    let registerName: CGFloat
    let registerBits: CGFloat
    let controlButton: CGFloat

    static func forWidth(_ width: CGFloat) -> Typography {
        switch width {
        case 950...:  // iPad 13" (1024-1032pt)
            return Typography(
                inspectorField: 117, memoryAddress: 46, memoryBytes: 41,
                memoryChars: 46, mnemonic: 34, register: 41,
                registerName: 27, registerBits: 13,
                controlButton: 41
            )
        case 600..<950:  // iPad 11" Baseline (820-834pt) & iPad mini
            return Typography(
                inspectorField: 96, memoryAddress: 38, memoryBytes: 34,
                memoryChars: 38, mnemonic: 28, register: 34,
                registerName: 20, registerBits: 11,
                controlButton: 34
            )
        case 425..<600:  // iPhone 16 Plus, 16/17/18 Pro Max (430-440pt)
            return Typography(
                inspectorField: 51, memoryAddress: 20, memoryBytes: 18,
                memoryChars: 20, mnemonic: 15, register: 18,
                registerName: 12, registerBits: 8,
                controlButton: 18
            )
        case 410..<425:  // iPhone Air (420pt)
            return Typography(
                inspectorField: 48, memoryAddress: 19, memoryBytes: 17,
                memoryChars: 19, mnemonic: 14, register: 17,
                registerName: 12, registerBits: 8,
                controlButton: 17
            )
        default:  // iPhone 16, 16e, 16 Pro, 17, 17e, 17 Pro, 18, 18 Pro (390-402pt)
            return Typography(
                inspectorField: 46, memoryAddress: 18, memoryBytes: 16,
                memoryChars: 18, mnemonic: 13, register: 16,
                registerName: 12, registerBits: 8,
                controlButton: 16
            )
        }
    }
}

extension Typography {
    enum Style {
        case inspectorField
        case memoryAddress
        case memoryBytes
        case memoryChars
        case mnemonic
        case register
        case registerName
        case registerBits
        case controlButton
    }

    func font(for style: Style) -> Font {
        switch style {
        case .inspectorField:
            return .custom("DSEG7Classic-Regular", size: inspectorField)
        case .memoryAddress:
            return .system(size: memoryAddress, weight: .regular, design: .monospaced)
        case .memoryBytes:
            return .custom("DSEG7Classic-Regular", size:  memoryBytes)
        case .memoryChars:
            return .system(size: memoryChars, weight: .regular, design: .monospaced)
        case .mnemonic:
            return .system(size: mnemonic, weight: .semibold, design: .monospaced)
        case .register:
            return .custom("DSEG7Classic-Regular", size: register)
        case .registerName:
            return .system(size: registerName, weight: .semibold, design: .monospaced)
        case .registerBits:
            return .system(size: registerBits, weight: .medium, design: .monospaced)
        case .controlButton:
            return .system(size: controlButton, weight: .medium, design: .default)
        }
    }
}

private struct FontModifier: ViewModifier {
    @Environment(\.typography) var typography
    let style: Typography.Style

    func body(content: Content) -> some View {
        content
            .font(typography.font(for: style))
    }
}

extension View {
    func font(_ style: Typography.Style) -> some View {
        modifier(FontModifier(style: style))
    }
}

extension EnvironmentValues {
    @Entry var typography: Typography = .forWidth(834)
}
