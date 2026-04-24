import SwiftUI

struct InlineProgressBar: View {
    let fraction: Double
    let height: CGFloat
    let trackStyle: AnyShapeStyle
    let fillStyle: AnyShapeStyle

    init(
        fraction: Double,
        height: CGFloat = 8,
        trackStyle: AnyShapeStyle = AnyShapeStyle(Color.black.opacity(0.08)),
        fillStyle: AnyShapeStyle
    ) {
        self.fraction = fraction
        self.height = height
        self.trackStyle = trackStyle
        self.fillStyle = fillStyle
    }

    var body: some View {
        GeometryReader { geo in
            let clamped = fraction.isFinite ? min(max(fraction, 0), 1) : 0
            let width = max(0, geo.size.width * clamped)
            ZStack(alignment: .leading) {
                Capsule().fill(trackStyle)
                Capsule().fill(fillStyle).frame(width: width)
            }
        }
        .frame(height: height)
    }
}
