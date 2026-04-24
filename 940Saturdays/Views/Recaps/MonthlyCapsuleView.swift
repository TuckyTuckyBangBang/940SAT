import SwiftUI
import SwiftData

struct MonthlyCapsuleView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \DailyReflection.date, order: .reverse) private var allReflections: [DailyReflection]

    let child: Child
    let referenceDate: Date

    @State private var shareImage: UIImage?
    @State private var showShareSheet: Bool = false

    init(child: Child, referenceDate: Date = .now) {
        self.child = child
        self.referenceDate = referenceDate
    }

    private var monthInterval: DateInterval {
        Calendar.current.dateInterval(of: .month, for: referenceDate)
            ?? DateInterval(start: referenceDate, duration: 30 * 86400)
    }

    private var daysInMonth: Int {
        Calendar.current.range(of: .day, in: .month, for: referenceDate)?.count ?? 30
    }

    private var reflectionsThisMonth: [DailyReflection] {
        allReflections.filter { r in
            r.childId == child.id && monthInterval.contains(r.date)
        }
    }

    private var daysPresent: Int {
        Set(reflectionsThisMonth.map { Calendar.current.startOfDay(for: $0.date) }).count
    }

    private var memoriesCount: Int {
        reflectionsThisMonth.filter { !($0.memory?.isEmpty ?? true) }.count
    }

    private var photosCount: Int {
        reflectionsThisMonth.filter { $0.photoData != nil }.count
    }

    private var topMemories: [DailyReflection] {
        reflectionsThisMonth
            .filter { !($0.memory?.isEmpty ?? true) }
            .sorted { $0.presenceRating > $1.presenceRating }
            .prefix(3)
            .map { $0 }
    }

    private var monthName: String {
        referenceDate.formatted(.dateTime.month(.wide))
    }

    var body: some View {
        ZStack {
            BrandColors.darkBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 22) {
                    dismissBar
                    header
                    statsRow
                    monthlyProgress
                    photoCollage
                    memoryHighlights
                    shareButton
                }
                .padding(20)
                .padding(.bottom, 32)
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let shareImage { ShareSheet(items: [shareImage]) }
        }
    }

    private var dismissBar: some View {
        HStack {
            Spacer()
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(.white.opacity(0.3))
            }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("TIME CAPSULE")
                .sectionLabel()
                .foregroundStyle(BrandColors.lightPurple)
            Text("\(monthName) with \(child.name)")
                .font(BrandTypography.headline(22, weight: .bold))
                .tracking(-0.4)
                .foregroundStyle(.white)
        }
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            statCard(value: "\(daysPresent)", label: daysPresent == 1 ? "Day present" : "Days present")
            statCard(value: "\(memoriesCount)", label: memoriesCount == 1 ? "Memory" : "Memories")
            statCard(value: "\(photosCount)", label: photosCount == 1 ? "Photo" : "Photos")
        }
    }

    private func statCard(value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(BrandTypography.display(26, weight: .heavy))
                .foregroundStyle(.white)
            Text(label)
                .font(BrandTypography.body(10, weight: .semibold))
                .tracking(0.5)
                .textCase(.uppercase)
                .foregroundStyle(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var monthlyProgress: some View {
        let pct = Int((Double(daysPresent) / Double(daysInMonth)) * 100)
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("THIS MONTH")
                    .sectionLabel()
                    .foregroundStyle(.white.opacity(0.4))
                Spacer()
                Text("\(daysPresent) of \(daysInMonth) · \(pct)%")
                    .font(BrandTypography.body(11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))
            }
            InlineProgressBar(
                fraction: Double(daysPresent) / Double(daysInMonth),
                height: 8,
                trackStyle: AnyShapeStyle(Color.white.opacity(0.1)),
                fillStyle: AnyShapeStyle(BrandGradients.primary)
            )
        }
        .padding(16)
        .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    @ViewBuilder
    private var photoCollage: some View {
        let photos = reflectionsThisMonth.filter { $0.photoData != nil }

        if photos.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "photo.stack")
                    .font(.system(size: 32))
                    .foregroundStyle(.white.opacity(0.25))
                Text("No photos yet this month")
                    .font(BrandTypography.body(12))
                    .foregroundStyle(.white.opacity(0.4))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 32)
            .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        } else {
            HStack(spacing: 6) {
                if let first = photos.first {
                    collagePhoto(first)
                        .frame(maxWidth: .infinity)
                        .aspectRatio(1, contentMode: .fit)
                }

                let rest = Array(photos.dropFirst().prefix(2))
                if !rest.isEmpty {
                    VStack(spacing: 6) {
                        ForEach(rest) { r in
                            collagePhoto(r)
                                .frame(maxWidth: .infinity)
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                    .frame(width: 110)
                }
            }
        }
    }

    private func collagePhoto(_ reflection: DailyReflection) -> some View {
        Color.clear
            .overlay {
                if let data = reflection.photoData, let ui = UIImage(data: data) {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFill()
                } else {
                    Color.white.opacity(0.05)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var memoryHighlights: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("MEMORY HIGHLIGHTS")
                .sectionLabel()
                .foregroundStyle(.white.opacity(0.4))

            if topMemories.isEmpty {
                Text("Memories from this month will appear here.")
                    .font(BrandTypography.body(12))
                    .foregroundStyle(.white.opacity(0.4))
                    .padding(.vertical, 12)
            } else {
                VStack(spacing: 8) {
                    ForEach(topMemories) { m in
                        memoryRow(m)
                    }
                }
            }
        }
    }

    private func memoryRow(_ r: DailyReflection) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 2) {
                Text(r.date.formatted(.dateTime.day()))
                    .font(BrandTypography.display(18, weight: .heavy))
                    .foregroundStyle(.white)
                Text(r.date.formatted(.dateTime.month(.abbreviated)).uppercased())
                    .font(BrandTypography.body(9, weight: .bold))
                    .tracking(1)
                    .foregroundStyle(.white.opacity(0.4))
            }
            .frame(width: 44)

            VStack(alignment: .leading, spacing: 4) {
                Text(r.memory ?? "")
                    .font(BrandTypography.body(13))
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 2) {
                    ForEach(0..<5, id: \.self) { i in
                        Image(systemName: i < r.presenceRating ? "heart.fill" : "heart")
                            .font(.system(size: 8))
                            .foregroundStyle(i < r.presenceRating ? BrandColors.rose : Color.white.opacity(0.2))
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(12)
        .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var shareButton: some View {
        let card = MonthlyShareCard(
            childName: child.name,
            monthName: monthName,
            daysPresent: daysPresent,
            memoriesCount: memoriesCount,
            photosCount: photosCount
        )

        return VStack(spacing: 12) {
            card
            Button {
                let renderer = ImageRenderer(content: card.frame(width: 360, height: 520))
                renderer.scale = 3
                if let img = renderer.uiImage {
                    shareImage = img
                    showShareSheet = true
                }
            } label: {
                Label("Share \(monthName) recap", systemImage: "square.and.arrow.up")
                    .font(BrandTypography.body(14, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(BrandGradients.primary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }
}

struct MonthlyShareCard: View {
    let childName: String
    let monthName: String
    let daysPresent: Int
    let memoriesCount: Int
    let photosCount: Int

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 6) {
                Text("TIME CAPSULE")
                    .font(BrandTypography.body(10, weight: .heavy))
                    .tracking(1.8)
                    .foregroundStyle(.white.opacity(0.6))
                Text(monthName)
                    .font(BrandTypography.display(32, weight: .heavy))
                    .foregroundStyle(.white)
                Text("with \(childName)")
                    .font(BrandTypography.body(14, weight: .medium))
                    .foregroundStyle(.white.opacity(0.7))
            }

            Divider()
                .overlay(Color.white.opacity(0.15))
                .padding(.horizontal, 20)

            VStack(spacing: 14) {
                shareStat(number: daysPresent, label: daysPresent == 1 ? "day present" : "days present")
                shareStat(number: memoriesCount, label: memoriesCount == 1 ? "memory captured" : "memories captured")
                shareStat(number: photosCount, label: photosCount == 1 ? "photo kept" : "photos kept")
            }
            .padding(.vertical, 6)

            Spacer()

            Text("940saturdays.com")
                .font(BrandTypography.body(10, weight: .heavy))
                .tracking(1.5)
                .foregroundStyle(.white.opacity(0.4))
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .frame(height: 520)
        .background(BrandGradients.darkPurple, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func shareStat(number: Int, label: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("\(number)")
                .font(BrandTypography.display(32, weight: .heavy))
                .foregroundStyle(.white)
                .frame(minWidth: 52, alignment: .trailing)
            Text(label)
                .font(BrandTypography.body(13, weight: .medium))
                .foregroundStyle(.white.opacity(0.75))
            Spacer()
        }
    }
}
