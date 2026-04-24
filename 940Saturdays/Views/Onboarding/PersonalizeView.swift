import SwiftUI

struct OnboardingChild: Identifiable, Equatable {
    let id = UUID()
    var name: String = ""
    var birthday: Date = Calendar.current.date(byAdding: .year, value: -4, to: .now) ?? .now
}

struct PersonalizeView: View {
    @State private var children: [OnboardingChild] = [OnboardingChild()]
    @State private var activeIndex: Int = 0

    let onContinue: ([OnboardingChild]) -> Void

    private var activeChild: OnboardingChild {
        children[activeIndex]
    }

    private var canContinue: Bool {
        children.allSatisfy { !$0.name.trimmingCharacters(in: .whitespaces).isEmpty }
    }

    var body: some View {
        ZStack {
            BrandColors.darkBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    header

                    if children.count > 1 {
                        childTabs
                    }

                    nameField
                    birthdayPicker
                    ageDisplay
                    saturdayCard

                    addChildButton

                    privacyRow

                    Button(action: {
                        if canContinue { onContinue(children) }
                    }) {
                        Text("Make them count →")
                            .font(BrandTypography.body(16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(BrandGradients.primary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .opacity(canContinue ? 1 : 0.4)
                            .shadow(color: BrandColors.indigo.opacity(0.4), radius: 16, y: 6)
                    }
                    .disabled(!canContinue)
                    .padding(.top, 4)
                }
                .padding(24)
            }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text("Let's personalize this")
                .font(BrandTypography.headline(24, weight: .bold))
                .tracking(-0.4)
                .foregroundStyle(.white)
            Text("A number you'll never forget.")
                .font(BrandTypography.body(13))
                .foregroundStyle(.white.opacity(0.4))
        }
        .padding(.top, 20)
    }

    private var childTabs: some View {
        HStack(spacing: 8) {
            ForEach(Array(children.enumerated()), id: \.element.id) { index, child in
                HStack(spacing: 6) {
                    Text(child.name.isEmpty ? "Child \(index + 1)" : child.name)
                        .font(BrandTypography.body(12, weight: .semibold))
                        .foregroundStyle(index == activeIndex ? .white : .white.opacity(0.5))

                    if children.count > 1 {
                        Button {
                            children.remove(at: index)
                            activeIndex = min(activeIndex, children.count - 1)
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 14))
                                .foregroundStyle(.white.opacity(0.4))
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    index == activeIndex
                        ? AnyShapeStyle(BrandGradients.primary)
                        : AnyShapeStyle(Color.white.opacity(0.08)),
                    in: Capsule()
                )
                .onTapGesture { activeIndex = index }
            }
        }
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(children.count > 1 ? "CHILD \(activeIndex + 1) NAME" : "CHILD'S NAME")
                .sectionLabel()
                .foregroundStyle(.white.opacity(0.4))

            TextField("", text: Binding(
                get: { children[activeIndex].name },
                set: { children[activeIndex].name = $0 }
            ), prompt: Text("Emma").foregroundStyle(.white.opacity(0.25)))
                .font(BrandTypography.body(16))
                .foregroundStyle(.white)
                .padding(14)
                .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
        }
    }

    private var birthdayPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("BIRTHDAY")
                .sectionLabel()
                .foregroundStyle(.white.opacity(0.4))

            DatePicker(
                "",
                selection: Binding(
                    get: { children[activeIndex].birthday },
                    set: { children[activeIndex].birthday = $0 }
                ),
                in: minBirthday...Date.now,
                displayedComponents: .date
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            .colorScheme(.dark)
            .frame(maxWidth: .infinity)
            .padding(8)
            .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private var ageDisplay: some View {
        Group {
            let child = activeChild
            if !child.name.isEmpty {
                Text(SaturdayCalculator.ageString(birthday: child.birthday, name: child.name))
                    .font(BrandTypography.body(13, weight: .medium))
                    .foregroundStyle(BrandColors.lightPurple)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var saturdayCard: some View {
        VStack(spacing: 12) {
            Text("YOU HAVE")
                .sectionLabel()
                .foregroundStyle(.white.opacity(0.4))

            if children.count <= 1 {
                let remaining = SaturdayCalculator.saturdaysRemaining(birthday: activeChild.birthday)
                Text("\(remaining)")
                    .font(BrandTypography.display(56, weight: .heavy))
                    .foregroundStyle(.white)

                Text("Saturdays left with \(activeChild.name.isEmpty ? "them" : activeChild.name)")
                    .font(BrandTypography.body(14))
                    .foregroundStyle(BrandColors.lightPurple)

                ProgressView(value: SaturdayCalculator.progressFraction(birthday: activeChild.birthday))
                    .tint(BrandColors.purple)
                    .padding(.top, 4)
            } else {
                HStack(spacing: 12) {
                    ForEach(children) { child in
                        VStack(spacing: 4) {
                            Text("\(SaturdayCalculator.saturdaysRemaining(birthday: child.birthday))")
                                .font(BrandTypography.display(28, weight: .heavy))
                                .foregroundStyle(.white)
                            Text(child.name.isEmpty ? "—" : child.name)
                                .font(BrandTypography.body(11))
                                .foregroundStyle(BrandColors.lightPurple)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }

                let total = children.map { SaturdayCalculator.saturdaysRemaining(birthday: $0.birthday) }.reduce(0, +)
                Text("\(total) total Saturdays across your family")
                    .font(BrandTypography.body(12))
                    .foregroundStyle(.white.opacity(0.5))

                ProgressView(value: SaturdayCalculator.progressFraction(birthday: activeChild.birthday))
                    .tint(BrandColors.purple)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(BrandColors.indigo.opacity(0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(BrandColors.indigo.opacity(0.3), lineWidth: 1)
                )
        )
    }

    private var addChildButton: some View {
        Button {
            children.append(OnboardingChild())
            activeIndex = children.count - 1
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "plus")
                Text("Add another child")
            }
            .font(BrandTypography.body(13, weight: .medium))
            .foregroundStyle(.white.opacity(0.5))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
                    .foregroundStyle(Color.white.opacity(0.15))
            )
        }
    }

    private var privacyRow: some View {
        HStack(spacing: 6) {
            Image(systemName: "lock.fill")
                .font(.system(size: 10))
            Text("All data stored on your device only. Never shared.")
        }
        .font(BrandTypography.body(11))
        .foregroundStyle(.white.opacity(0.3))
    }

    private var minBirthday: Date {
        Calendar.current.date(from: DateComponents(year: 2006, month: 1, day: 1)) ?? Date.distantPast
    }
}

#Preview {
    PersonalizeView(onContinue: { _ in })
}
