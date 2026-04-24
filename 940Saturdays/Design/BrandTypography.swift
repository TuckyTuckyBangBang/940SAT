import SwiftUI

enum BrandTypography {
    static func display(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    static func headline(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func body(_ size: CGFloat = 14, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func label(_ size: CGFloat = 11, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
}

extension View {
    func brandTitle() -> some View {
        self.font(BrandTypography.headline(28, weight: .bold))
            .tracking(-0.5)
    }

    func sectionLabel() -> some View {
        self.font(BrandTypography.label(11, weight: .semibold))
            .tracking(1.2)
            .textCase(.uppercase)
    }
}
