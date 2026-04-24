import SwiftUI

enum BrandGradients {
    static let primary = LinearGradient(
        colors: [BrandColors.indigo, BrandColors.purple],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let warmth = LinearGradient(
        colors: [BrandColors.amber, BrandColors.orange],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let presence = LinearGradient(
        colors: [BrandColors.emerald, BrandColors.emeraldDark],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let warmYellow = LinearGradient(
        colors: [BrandColors.warmYellow1, BrandColors.warmYellow2],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let darkPurple = LinearGradient(
        colors: [
            Color(red: 55/255, green: 48/255, blue: 163/255),
            Color(red: 124/255, green: 58/255, blue: 237/255)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
