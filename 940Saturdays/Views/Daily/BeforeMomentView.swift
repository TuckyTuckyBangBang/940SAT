import SwiftUI

struct BeforeMomentView: View {
    let child: Child
    let routine: RoutineSettings
    let onDismiss: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            BrandColors.lightBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    header
                    notificationPreview
                    promptCard
                    timeline
                    Spacer(minLength: 12)
                    cta
                }
                .padding(24)
            }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("Before the moment")
                .font(BrandTypography.headline(22, weight: .bold))
                .tracking(-0.4)
                .foregroundStyle(.black)
            Text("A small ritual before \(child.name)'s world meets yours.")
                .font(BrandTypography.body(13))
                .foregroundStyle(.black.opacity(0.5))
                .multilineTextAlignment(.center)
        }
        .padding(.top, 12)
    }

    private var isInfantToddler: Bool {
        AgeBand.forAge(birthday: child.birthday) == .infantToddler
    }

    private var notificationPreview: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(BrandGradients.primary)
                .frame(width: 32, height: 32)
                .overlay(Text("940").font(.system(size: 10, weight: .heavy)).foregroundStyle(.white))

            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text("940 SATURDAYS")
                        .font(BrandTypography.body(10, weight: .semibold))
                        .tracking(0.5)
                        .foregroundStyle(.black.opacity(0.55))
                    Spacer()
                    Text("now")
                        .font(BrandTypography.body(10))
                        .foregroundStyle(.black.opacity(0.4))
                }
                Text("Dinner in 30. Tonight: “\(PromptLibrary.prompt(for: child.birthday))”")
                    .font(BrandTypography.body(12, weight: .medium))
                    .foregroundStyle(.black.opacity(0.85))
                    .lineLimit(2)
            }
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(.black.opacity(0.05), lineWidth: 1)
        )
    }

    private var promptCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(isInfantToddler
                 ? "TONIGHT WITH \(child.name.uppercased())"
                 : "ASK \(child.name.uppercased()) TONIGHT")
                .sectionLabel()
                .foregroundStyle(BrandColors.orange)
            Text(PromptLibrary.prompt(for: child.birthday))
                .font(BrandTypography.body(18, weight: .bold))
                .foregroundStyle(.black)
                .tracking(-0.3)
                .fixedSize(horizontal: false, vertical: true)
            Text(isInfantToddler
                 ? "Just this. Phone away, eyes on \(child.name)."
                 : "Ask once. Then really listen. That's it.")
                .font(BrandTypography.body(13))
                .foregroundStyle(.black.opacity(0.6))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(BrandGradients.warmYellow, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var timeline: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("TONIGHT")
                .sectionLabel()
                .foregroundStyle(.black.opacity(0.4))

            VStack(spacing: 10) {
                timelineRow(time: routine.homeTime, label: "Home", highlighted: true)
                timelineRow(time: oneHourAfter(routine.homeTime), label: "Dinner")
                timelineRow(time: routine.bedtime, label: "Bedtime")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(BrandColors.lightCard, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func timelineRow(time: Date, label: String, highlighted: Bool = false) -> some View {
        HStack(spacing: 14) {
            Circle()
                .fill(highlighted ? AnyShapeStyle(BrandColors.amber) : AnyShapeStyle(Color.black.opacity(0.2)))
                .frame(width: 10, height: 10)
            Text(label)
                .font(BrandTypography.body(14, weight: .medium))
                .foregroundStyle(.black.opacity(0.75))
            Spacer()
            if highlighted {
                Text("NOW")
                    .font(BrandTypography.body(9, weight: .heavy))
                    .tracking(1)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(BrandColors.amber, in: Capsule())
            }
            Text(time.formatted(date: .omitted, time: .shortened))
                .font(BrandTypography.body(13, weight: .semibold))
                .foregroundStyle(.black.opacity(0.6))
                .monospacedDigit()
        }
    }

    private var cta: some View {
        Button {
            HapticFeedback.light()
            onDismiss()
            dismiss()
        } label: {
            Text("Phone going down 🌙")
                .font(BrandTypography.body(15, weight: .semibold))
                .foregroundStyle(.black.opacity(0.7))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.black.opacity(0.06), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func oneHourAfter(_ date: Date) -> Date {
        Calendar.current.date(byAdding: .minute, value: 60, to: date) ?? date
    }
}
