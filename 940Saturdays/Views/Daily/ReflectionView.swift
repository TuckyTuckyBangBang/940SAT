import SwiftUI

struct ReflectionView: View {
    let child: Child

    @Binding var rating: Int
    @Binding var memory: String

    let hasPremium: Bool
    let onUpgradeTap: () -> Void
    let onNext: () -> Void
    let onSkip: () -> Void

    var body: some View {
        ZStack {
            BrandColors.darkBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    header
                    heartRating
                    memoryField
                    Spacer(minLength: 12)
                    ctaRow
                }
                .padding(24)
            }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "moon.fill")
                    .foregroundStyle(BrandColors.lightPurple)
                Text("\(Date().formatted(.dateTime.hour().minute())) · Kids are asleep")
                    .font(BrandTypography.body(12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.5))
            }
            Text("How was tonight?")
                .font(BrandTypography.headline(26, weight: .bold))
                .tracking(-0.5)
                .foregroundStyle(.white)
            Text("with \(child.name)")
                .font(BrandTypography.body(13))
                .foregroundStyle(.white.opacity(0.4))
        }
        .padding(.top, 12)
    }

    private var heartRating: some View {
        VStack(spacing: 14) {
            HStack(spacing: 10) {
                ForEach(1...5, id: \.self) { i in
                    Button {
                        rating = i
                        HapticFeedback.light()
                    } label: {
                        Image(systemName: i <= rating ? "heart.fill" : "heart")
                            .font(.system(size: 32))
                            .foregroundStyle(i <= rating ? BrandColors.rose : Color.white.opacity(0.25))
                            .scaleEffect(i <= rating ? 1.0 : 0.92)
                            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: rating)
                    }
                }
            }
            Text(ratingLabel)
                .font(BrandTypography.body(13, weight: .medium))
                .foregroundStyle(.white.opacity(0.75))
                .multilineTextAlignment(.center)
                .frame(minHeight: 36)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    @ViewBuilder
    private var memoryField: some View {
        if hasPremium {
            VStack(alignment: .leading, spacing: 10) {
                Text("A MOMENT TO REMEMBER")
                    .sectionLabel()
                    .foregroundStyle(.white.opacity(0.4))

                TextField("", text: $memory, prompt: Text("She told me about her imaginary friend's birthday party…").foregroundStyle(.white.opacity(0.25)), axis: .vertical)
                    .font(BrandTypography.body(14))
                    .foregroundStyle(.white)
                    .lineLimit(2...5)
                    .padding(14)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )

                Text("Optional")
                    .font(BrandTypography.body(11))
                    .foregroundStyle(.white.opacity(0.3))
            }
        } else {
            Button(action: onUpgradeTap) {
                HStack(spacing: 12) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(BrandColors.amberBright)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Save this moment")
                            .font(BrandTypography.body(13, weight: .semibold))
                            .foregroundStyle(.white)
                        Text("Upgrade to keep a memory from tonight")
                            .font(BrandTypography.body(11))
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    Spacer()
                    Text("Upgrade")
                        .font(BrandTypography.body(11, weight: .heavy))
                        .foregroundStyle(BrandColors.darkBackground)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(BrandColors.amberBright, in: Capsule())
                }
                .padding(14)
                .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(BrandColors.amberBright.opacity(0.3), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var ctaRow: some View {
        VStack(spacing: 12) {
            Button {
                if rating > 0 { onNext() }
            } label: {
                Text(hasPremium ? "Next →" : "Save reflection")
                    .font(BrandTypography.body(16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(BrandGradients.primary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .opacity(rating > 0 ? 1 : 0.4)
            }
            .disabled(rating == 0)

            if hasPremium {
                Button {
                    if rating > 0 { onSkip() }
                } label: {
                    Text("Skip photo — just save")
                        .font(BrandTypography.body(13, weight: .medium))
                        .foregroundStyle(.white.opacity(0.5))
                }
                .disabled(rating == 0)
            }
        }
    }

    private var ratingLabel: String {
        switch rating {
        case 5: return "Fully present — their brain just got exactly what it needs"
        case 3, 4: return "Pretty good tonight — every moment of eye contact counts"
        case 1, 2: return "Partly there — and that's still showing up"
        default: return "Tap a heart to rate tonight"
        }
    }
}
