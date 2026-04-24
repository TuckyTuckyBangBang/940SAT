import SwiftUI

struct CelebrationView: View {
    let child: Child
    let streak: Int
    let memoriesCount: Int
    let saturdaysRemaining: Int
    let daysPresentThisWeek: Int
    let weekPresence: [Bool]

    let onDone: () -> Void

    @State private var showConfetti: Bool = false
    @State private var shareImage: UIImage?
    @State private var showShareSheet: Bool = false

    private static let milestones: Set<Int> = [7, 14, 30, 60, 100, 200, 365]
    private var isMilestone: Bool { Self.milestones.contains(streak) }

    var body: some View {
        ZStack {
            BrandColors.darkBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    header
                    statsRow
                    weekProgress
                    shareCard
                    Spacer(minLength: 12)

                    Button {
                        HapticFeedback.success()
                        onDone()
                    } label: {
                        Text("Done for tonight ✓")
                            .font(BrandTypography.body(16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(BrandGradients.presence, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
                .padding(24)
            }

            if showConfetti {
                ConfettiOverlay()
                    .allowsHitTesting(false)
                    .transition(.opacity)
            }
        }
        .onAppear {
            if isMilestone {
                HapticFeedback.success()
                withAnimation(.easeIn(duration: 0.2)) { showConfetti = true }
            } else {
                HapticFeedback.light()
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let shareImage {
                ShareSheet(items: [shareImage])
            }
        }
    }

    private var header: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(BrandGradients.warmth)
                    .frame(width: 92, height: 92)
                    .shadow(color: BrandColors.orange.opacity(0.5), radius: 24, y: 8)
                Image(systemName: "star.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(.white)
            }
            .padding(.top, 16)

            Text("\(streak) day\(streak == 1 ? "" : "s")!")
                .font(BrandTypography.display(32, weight: .heavy))
                .foregroundStyle(.white)

            Text(streakContext)
                .font(BrandTypography.body(13))
                .foregroundStyle(.white.opacity(0.55))
                .multilineTextAlignment(.center)
        }
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            statCard(value: "\(streak)", label: "Streak")
            statCard(value: "\(memoriesCount)", label: "Memories")
            statCard(value: "\(saturdaysRemaining)", label: "Saturdays left")
        }
    }

    private func statCard(value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(BrandTypography.display(22, weight: .heavy))
                .foregroundStyle(.white)
            Text(label)
                .font(BrandTypography.body(10, weight: .semibold))
                .tracking(0.5)
                .textCase(.uppercase)
                .foregroundStyle(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var weekProgress: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("THIS WEEK")
                    .sectionLabel()
                    .foregroundStyle(.white.opacity(0.5))
                Spacer()
                Text("\(daysPresentThisWeek) of 7 days")
                    .font(BrandTypography.body(11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))
            }

            InlineProgressBar(
                fraction: Double(daysPresentThisWeek) / 7.0,
                height: 8,
                trackStyle: AnyShapeStyle(Color.white.opacity(0.1)),
                fillStyle: AnyShapeStyle(BrandGradients.presence)
            )

            HStack {
                let labels = ["M", "T", "W", "T", "F", "S", "S"]
                ForEach(0..<7, id: \.self) { i in
                    VStack(spacing: 4) {
                        Text(labels[i])
                            .font(BrandTypography.body(10, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.4))
                        Image(systemName: weekPresence[i] ? "heart.fill" : "xmark")
                            .font(.system(size: 10))
                            .foregroundStyle(weekPresence[i] ? BrandColors.emerald : Color.white.opacity(0.2))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var shareCard: some View {
        let cardView = ShareableStreakCard(childName: child.name, streak: streak)

        return VStack(spacing: 12) {
            cardView
            Button {
                let renderer = ImageRenderer(content: cardView.frame(width: 360, height: 200))
                renderer.scale = 3
                if let img = renderer.uiImage {
                    shareImage = img
                    showShareSheet = true
                }
            } label: {
                Label("Share this moment", systemImage: "square.and.arrow.up")
                    .font(BrandTypography.body(13, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.horizontal, 14).padding(.vertical, 10)
                    .background(Color.white.opacity(0.08), in: Capsule())
            }
        }
    }

    private var streakContext: String {
        switch streak {
        case 1: return "One day. This is how it starts."
        case 2...6: return "\(streak) days of presence with \(child.name)"
        case 7: return "One week of presence with \(child.name) 🎉"
        case 8...13: return "Past the first week — showing up with \(child.name)"
        case 14: return "Two weeks of presence with \(child.name)"
        case 15...29: return "\(streak) days and counting with \(child.name)"
        case 30: return "A whole month. \(child.name)'s new normal is you."
        case 31...99: return "\(streak) days of presence with \(child.name)"
        case 100: return "100 days. You're rewriting the default."
        case 101...364: return "\(streak) days strong with \(child.name)"
        case 365: return "One year of showing up. \(child.name) will remember."
        default: return "\(streak) days with \(child.name)"
        }
    }
}

struct ShareableStreakCard: View {
    let childName: String
    let streak: Int

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "heart.fill")
                .font(.system(size: 20))
                .foregroundStyle(.white)
            Text("\(streak) \(streak == 1 ? "day" : "days")")
                .font(BrandTypography.display(34, weight: .heavy))
                .foregroundStyle(.white)
            Text("of presence with \(childName)")
                .font(BrandTypography.body(14, weight: .medium))
                .foregroundStyle(.white.opacity(0.85))
            Text("940saturdays.com")
                .font(BrandTypography.body(10, weight: .semibold))
                .foregroundStyle(.white.opacity(0.5))
                .tracking(1)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(BrandGradients.darkPurple, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct ConfettiOverlay: View {
    @State private var animate: Bool = false
    private let emojis = ["🎉", "✨", "💜", "🌟", "🧡"]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<28, id: \.self) { i in
                    Text(emojis[i % emojis.count])
                        .font(.system(size: CGFloat.random(in: 16...28)))
                        .position(
                            x: CGFloat.random(in: 0...geo.size.width),
                            y: animate ? geo.size.height + 40 : -40
                        )
                        .opacity(animate ? 0 : 1)
                        .animation(
                            .easeIn(duration: Double.random(in: 1.6...2.6))
                                .delay(Double(i) * 0.04),
                            value: animate
                        )
                }
            }
            .onAppear { animate = true }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
