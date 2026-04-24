import SwiftUI

struct PaywallBanner: View {
    let trialDaysRemaining: Int
    let introWeeklyPrice: String?
    let onTap: () -> Void
    let onDismiss: () -> Void

    private var message: String {
        let weekly = introWeeklyPrice ?? "$2.21/week"
        switch trialDaysRemaining {
        case 7, 6:
            return "Your trial is active. Lock in the early price → \(weekly)"
        case 4, 5:
            return "Loving your reflections? Lock in \(weekly) before the trial ends."
        case 2, 3:
            return "Trial ends in \(trialDaysRemaining) days. Keep your memories going — \(weekly)"
        case 1:
            return "Trial ends tomorrow. Don't lose your streak — \(weekly)"
        case 0:
            return "Trial ended. Upgrade to save memories — \(weekly)"
        default:
            return "Unlock full presence — \(weekly)"
        }
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(BrandColors.amberBright)

                Text(message)
                    .font(BrandTypography.body(12, weight: .medium))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)

                Spacer(minLength: 8)

                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white.opacity(0.55))
                        .frame(width: 22, height: 22)
                }
                .buttonStyle(.plain)
            }
            .padding(12)
            .background(BrandGradients.darkPurple, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
