import SwiftUI

/// a configurable 7-segment digit view (0-9)
public struct SevenSegmentDigit: View {
    public enum Style {
        case rounded
        case square
    }
    
    private static let segmentMap: [Int: [Bool]] = [
        // a,      b,     c,     d,     e,     f,     g
        0: [true,  true,  true,  true,  true,  true,  false],
        1: [false, true,  true,  false, false, false, false],
        2: [true,  true,  false, true,  true,  false, true ],
        3: [true,  true,  true,  true,  false, false, true ],
        4: [false, true,  true,  false, false, true,  true ],
        5: [true,  false, true,  true,  false, true,  true ],
        6: [true,  false, true,  true,  true,  true,  true ],
        7: [true,  true,  true,  false, false, false, false],
        8: [true,  true,  true,  true,  true,  true,  true ],
        9: [true,  true,  true,  true,  false, true,  true ]
    ]
    
    public var value: Int
    public var onColor: Color
    public var offColor: Color
    public var lineWidth: CGFloat
    public var style: Style
    public var aspectRatio: CGFloat
    public var slantDegrees: CGFloat
    
    public var showsDecimalPoint: Bool
    public var decimalPointColor: Color
    
    public init(value: Int,
                onColor: Color = .red,
                offColor: Color = .red.opacity(0.2),
                lineWidth: CGFloat = 12,
                style: Style = .rounded,
                aspectRatio: CGFloat = 0.55,
                slantDegrees: CGFloat = 0,
                showsDecimalPoint: Bool = false,
                decimalPointColor: Color? = nil) {
        self.value = value
        self.onColor = onColor
        self.offColor = offColor
        self.lineWidth = lineWidth
        self.style = style
        self.aspectRatio = aspectRatio
        self.slantDegrees = slantDegrees
        self.showsDecimalPoint = showsDecimalPoint
        self.decimalPointColor = decimalPointColor ?? onColor
    }
    
    public var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let thickness = lineWidth
            let radius: CGFloat = style == .rounded ? thickness / 2 : 0
            let on = Self.segmentMap[value.clamped(to: 0...9)] ?? Array(repeating: false, count: 7)
            
            let shear = slantDegrees * .pi / 180
            let shearTransform = CGAffineTransform(a: 1, b: 0, c: tan(shear), d: 1, tx: 0, ty: 0)
            let extraPadding = abs(tan(shear)) * h / 2
            
            ZStack {
                /// aegment a (top)
                segmentHorizontal(x: thickness, y: thickness/2, width: w - 2*thickness, thickness: thickness, radius: radius)
                    .fill(on[0] ? onColor : offColor)
                /// segment b (top-right)
                segmentVertical(x: w - thickness/2, y: thickness, height: h/2 - thickness, thickness: thickness, radius: radius)
                    .fill(on[1] ? onColor : offColor)
                /// segment c (bottom-right)
                segmentVertical(x: w - thickness/2, y: h/2 + thickness, height: h/2 - 1.5*thickness, thickness: thickness, radius: radius)
                    .fill(on[2] ? onColor : offColor)
                /// segment d (bottom)
                segmentHorizontal(x: thickness, y: h, width: w - 2*thickness, thickness: thickness, radius: radius)
                    .fill(on[3] ? onColor : offColor)
                /// decimal point (bottom-right)
                if showsDecimalPoint {
                    let dpDiameter = thickness*0.9
                    Circle()
                        .fill(decimalPointColor)
                        .frame(width: dpDiameter*1.4, height: dpDiameter*1.4)
                        .position(x: w - thickness/2 - dpDiameter*1.4/2 + thickness*2.6, y: h)
                }
                /// segment e (bottom-left)
                segmentVertical(x: thickness/2, y: h/2 + thickness, height: h/2 - 1.5*thickness, thickness: thickness, radius: radius)
                    .fill(on[4] ? onColor : offColor)
                /// segment f (top-left)
                segmentVertical(x: thickness/2, y: thickness, height: h/2 - thickness, thickness: thickness, radius: radius)
                    .fill(on[5] ? onColor : offColor)
                /// segment g (middle)
                segmentHorizontal(x: thickness, y: h/1.9, width: w - 2*thickness, thickness: thickness, radius: radius)
                    .fill(on[6] ? onColor : offColor)
            }
            .padding(.horizontal, extraPadding)
            .transformEffect(shearTransform)
            .animation(.smooth(duration: 0.2), value: value)
        }
        .aspectRatio(aspectRatio, contentMode: .fit)
        .accessibilityLabel(Text("Digit \(value)"))
    }
    
    private func segmentHorizontal(x: CGFloat, y: CGFloat, width: CGFloat, thickness: CGFloat, radius: CGFloat) -> some InsettableShape {
        RoundedRectangle(cornerRadius: radius)
            .inset(by: 0)
            .path(in: CGRect(x: x, y: y - thickness/2, width: width, height: thickness))
            .asShape()
    }
    
    private func segmentVertical(x: CGFloat, y: CGFloat, height: CGFloat, thickness: CGFloat, radius: CGFloat) -> some InsettableShape {
        RoundedRectangle(cornerRadius: radius)
            .inset(by: 0)
            .path(in: CGRect(x: x - thickness/2, y: y, width: thickness, height: height))
            .asShape()
    }
}

/// turn a Path into a Shape so we can fill it in-place
private struct PathShape: InsettableShape {
    var path: Path
    var insetAmount: CGFloat = 0
    
    func path(in rect: CGRect) -> Path { path }
    func inset(by amount: CGFloat) -> PathShape {
        var s = self
        s.insetAmount += amount
        return s
    }
}

private extension Path {
    func asShape() -> PathShape { PathShape(path: self) }
}

private extension Comparable {
    func clamped(to limits: ClosedRange<Self>) -> Self {
        min(max(self, limits.lowerBound), limits.upperBound)
    }
}

#Preview("SevenSegmentDigit") {
    VStack(spacing: 20) {
        /// defaults
        SevenSegmentDigit(value: 8, showsDecimalPoint: true)
            .frame(width: 120)
        /// Timex clock style
        HStack(spacing: 8) {
            ForEach(0..<10) { i in
                SevenSegmentDigit(value: i, onColor: .green, offColor: .green.opacity(0.2), lineWidth: 2.4, showsDecimalPoint: i % 2 == 0)
                    .frame(width: 32)
            }
        }
        .padding()
        .background(.black)
        HStack(spacing: 8) {
            ForEach(0..<10) { i in
                SevenSegmentDigit(value: i, onColor: .orange, offColor: .orange.opacity(0.2), lineWidth: 2.4, slantDegrees: -4)
                    .frame(width: 32)
            }
        }
        .padding()
        .background(.black)
    }
    .padding()
    .background(Color(.systemBackground))
}
