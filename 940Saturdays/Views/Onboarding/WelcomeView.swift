import SwiftUI

struct WelcomeView: View {
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            BrandColors.darkBackground.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(BrandGradients.primary)
                    .frame(width: 80, height: 80)
                    .overlay(
                        Text("940")
                            .font(BrandTypography.display(24, weight: .bold))
                            .foregroundStyle(.white)
                    )
                    .shadow(color: BrandColors.indigo.opacity(0.5), radius: 24, y: 8)

                VStack(spacing: 10) {
                    Text("940 Saturdays")
                        .font(BrandTypography.headline(28, weight: .bold))
                        .tracking(-0.5)
                        .foregroundStyle(.white)

                    Capsule()
                        .fill(BrandGradients.warmth)
                        .frame(width: 40, height: 3)

                    Text("Don't miss them.")
                        .font(BrandTypography.body(16, weight: .medium))
                        .foregroundStyle(.white.opacity(0.5))
                }

                Text("Research across 50,000+ families found that phone distraction during family time — called \"phubbing\" — significantly impacts children's emotional development. But even 15 minutes of undivided attention can change everything.")
                    .font(BrandTypography.body(13))
                    .foregroundStyle(.white.opacity(0.3))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
                    .padding(.top, 12)

                Spacer()

                Button(action: onContinue) {
                    Text("Let's start →")
                        .font(BrandTypography.body(16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(BrandGradients.primary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: BrandColors.indigo.opacity(0.4), radius: 16, y: 6)
                }
                .padding(.horizontal, 24)

                Text("No account needed · All data on your phone")
                    .font(BrandTypography.body(11))
                    .foregroundStyle(.white.opacity(0.18))
                    .padding(.bottom, 16)
            }
            .padding(.vertical, 24)
        }
    }
}

#Preview {
    WelcomeView(onContinue: {})
}
