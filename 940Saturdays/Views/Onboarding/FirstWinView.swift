import SwiftUI

struct FirstWinView: View {
    let childName: String
    let childBirthday: Date

    @State private var wakeUp: Date = Self.defaultTime(hour: 7)
    @State private var leave: Date = Self.defaultTime(hour: 8)
    @State private var homeTime: Date = Self.defaultTime(hour: 18)
    @State private var bedtime: Date = Self.defaultTime(hour: 20, minute: 30)

    let onContinue: (_ wakeUp: Date, _ leave: Date, _ homeTime: Date, _ bedtime: Date) -> Void

    var body: some View {
        ZStack {
            BrandColors.lightBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 28) {
                    VStack(spacing: 6) {
                        Text("You're all set.")
                            .font(BrandTypography.headline(24, weight: .bold))
                            .tracking(-0.4)
                            .foregroundStyle(.black)
                        Text("Here's tonight's prompt — and two quick questions.")
                            .font(BrandTypography.body(13))
                            .foregroundStyle(.black.opacity(0.5))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 16)

                    promptCard
                    routineSection

                    Button {
                        onContinue(wakeUp, leave, homeTime, bedtime)
                    } label: {
                        Text("Next →")
                            .font(BrandTypography.body(16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(BrandGradients.primary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .shadow(color: BrandColors.indigo.opacity(0.3), radius: 16, y: 6)
                    }

                    Text("One more step.")
                        .font(BrandTypography.body(11))
                        .foregroundStyle(.black.opacity(0.35))
                }
                .padding(24)
            }
        }
    }

    private var promptCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("TONIGHT'S PROMPT")
                .sectionLabel()
                .foregroundStyle(BrandColors.orange)

            Text(PromptLibrary.prompt(for: childBirthday))
                .font(BrandTypography.body(16, weight: .semibold))
                .foregroundStyle(.black)
                .fixedSize(horizontal: false, vertical: true)

            Text("Ask \(childName) and really listen.")
                .font(BrandTypography.body(13))
                .foregroundStyle(.black.opacity(0.6))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(BrandGradients.warmYellow, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var routineSection: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 10) {
                Text("MORNING")
                    .sectionLabel()
                    .foregroundStyle(.black.opacity(0.4))
                routineRow(
                    icon: "sun.max.fill",
                    tint: BrandColors.amber,
                    label: "When do they wake up?",
                    selection: $wakeUp
                )
                routineRow(
                    icon: "backpack.fill",
                    tint: BrandColors.amber,
                    label: "School or leave time?",
                    selection: $leave
                )
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("EVENING")
                    .sectionLabel()
                    .foregroundStyle(.black.opacity(0.4))
                routineRow(
                    icon: "house.fill",
                    tint: BrandColors.indigo,
                    label: "When do you get home?",
                    selection: $homeTime
                )
                routineRow(
                    icon: "moon.fill",
                    tint: BrandColors.indigo,
                    label: "What time is bedtime?",
                    selection: $bedtime
                )
            }
        }
    }

    private func routineRow(icon: String, tint: Color = BrandColors.indigo, label: String, selection: Binding<Date>) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(tint)
                .frame(width: 36, height: 36)
                .background(tint.opacity(0.1), in: Circle())

            Text(label)
                .font(BrandTypography.body(14))
                .foregroundStyle(.black.opacity(0.75))

            Spacer()

            DatePicker("", selection: selection, displayedComponents: .hourAndMinute)
                .labelsHidden()
        }
        .padding(14)
        .background(BrandColors.lightCard, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private static func defaultTime(hour: Int, minute: Int = 0) -> Date {
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: .now)
        comps.hour = hour
        comps.minute = minute
        return Calendar.current.date(from: comps) ?? .now
    }
}

#Preview {
    FirstWinView(
        childName: "Emma",
        childBirthday: Calendar.current.date(byAdding: .year, value: -4, to: .now)!,
        onContinue: { _, _, _, _ in }
    )
}
