import SwiftUI

struct DuringMomentView: View {
    let childName: String
    let onDone: () -> Void

    @State private var pulse: Bool = false

    private static let microFacts: [String] = [
        "Even infants sense when a parent is distracted by a phone.",
        "Back-and-forth interaction wires language, empathy, and emotional control.",
        "Children who feel 'phubbed' are more likely to withdraw or act out.",
        "15 minutes of undivided attention changes the shape of their day.",
        "Right now, you're giving them exactly what their brain needs."
    ]

    private var fact: String {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: .now) ?? 0
        return Self.microFacts[day % Self.microFacts.count]
    }

    var body: some View {
        ZStack {
            BrandColors.darkBackground.ignoresSafeArea()

            VStack(spacing: 28) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(BrandColors.emerald.opacity(0.15))
                        .frame(width: 180, height: 180)
                        .scaleEffect(pulse ? 1.06 : 0.94)
                    Circle()
                        .fill(BrandColors.emerald.opacity(0.08))
                        .frame(width: 260, height: 260)
                        .scaleEffect(pulse ? 1.12 : 0.88)
                    Image(systemName: "heart.fill")
                        .font(.system(size: 52))
                        .foregroundStyle(BrandColors.emerald)
                        .scaleEffect(pulse ? 1.05 : 0.95)
                }
                .animation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true), value: pulse)
                .onAppear { pulse = true }

                VStack(spacing: 8) {
                    Text("Be here now.")
                        .font(BrandTypography.headline(22, weight: .bold))
                        .tracking(-0.3)
                        .foregroundStyle(BrandColors.emerald)

                    Text("No notifications. No check-ins. \(childName) is right in front of you.")
                        .font(BrandTypography.body(13))
                        .foregroundStyle(.white.opacity(0.35))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                HStack(spacing: 6) {
                    Circle().fill(BrandColors.emerald).frame(width: 6, height: 6)
                        .scaleEffect(pulse ? 1.3 : 0.7)
                        .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: pulse)
                    Text("Present with \(childName)")
                        .font(BrandTypography.body(11, weight: .medium))
                        .foregroundStyle(BrandColors.emerald.opacity(0.8))
                }

                Spacer()

                Text(fact)
                    .font(BrandTypography.body(11))
                    .foregroundStyle(.white.opacity(0.18))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .italic()

                Button(action: onDone) {
                    Text("Family time is over")
                        .font(BrandTypography.body(12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.3))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .overlay(
                            Capsule().stroke(Color.white.opacity(0.15), lineWidth: 1)
                        )
                }
                .padding(.bottom, 16)
            }
        }
    }
}
