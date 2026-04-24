import SwiftUI
import SwiftData

struct WeeklyRecapView: View {
    @Environment(\.modelContext) private var modelContext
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

    private var weekInterval: DateInterval {
        Calendar.current.dateInterval(of: .weekOfYear, for: referenceDate)
            ?? DateInterval(start: referenceDate, duration: 7 * 86400)
    }

    private var reflectionsThisWeek: [DailyReflection] {
        allReflections.filter { r in
            r.childId == child.id && weekInterval.contains(r.date)
        }
    }

    private var daysPresent: Int {
        Set(reflectionsThisWeek.map { Calendar.current.startOfDay(for: $0.date) }).count
    }

    private var favoriteReflection: DailyReflection? {
        reflectionsThisWeek
            .filter { $0.memory != nil && !($0.memory?.isEmpty ?? true) }
            .max(by: { $0.presenceRating < $1.presenceRating })
    }

    private var photos: [DailyReflection] {
        reflectionsThisWeek.filter { $0.photoData != nil }
    }

    var body: some View {
        ZStack {
            BrandColors.darkBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 22) {
                    dismissBar
                    header
                    bigStat
                    weekDots
                    photoGrid
                    if let favorite = favoriteReflection {
                        favoriteCard(favorite)
                    }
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
            Text("YOUR WEEK WITH \(child.name.uppercased())")
                .sectionLabel()
                .foregroundStyle(BrandColors.lightPurple)
            Text(weekDateRange)
                .font(BrandTypography.body(13))
                .foregroundStyle(.white.opacity(0.5))
        }
    }

    private var weekDateRange: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let start = formatter.string(from: weekInterval.start)
        let end = formatter.string(
            from: Calendar.current.date(byAdding: .day, value: -1, to: weekInterval.end) ?? weekInterval.end
        )
        return "\(start) – \(end)"
    }

    private var bigStat: some View {
        VStack(spacing: 14) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(daysPresent)")
                    .font(BrandTypography.display(64, weight: .heavy))
                    .foregroundStyle(.white)
                VStack(alignment: .leading, spacing: 0) {
                    Text("of 7")
                        .font(BrandTypography.body(20, weight: .bold))
                        .foregroundStyle(.white.opacity(0.6))
                    Text("days present")
                        .font(BrandTypography.body(12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.5))
                }
            }

            InlineProgressBar(
                fraction: Double(daysPresent) / 7.0,
                height: 8,
                trackStyle: AnyShapeStyle(Color.white.opacity(0.1)),
                fillStyle: AnyShapeStyle(BrandGradients.presence)
            )
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var weekDots: some View {
        let presence = weekPresence()
        let labels = ["M", "T", "W", "T", "F", "S", "S"]

        return HStack {
            ForEach(0..<7, id: \.self) { i in
                VStack(spacing: 6) {
                    Text(labels[i])
                        .font(BrandTypography.body(11, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.4))
                    Image(systemName: presence[i] ? "heart.fill" : "circle")
                        .font(.system(size: 13))
                        .foregroundStyle(presence[i] ? BrandColors.rose : Color.white.opacity(0.2))
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 14)
        .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func weekPresence() -> [Bool] {
        let cal = Calendar.current
        let days = Set(reflectionsThisWeek.map { cal.startOfDay(for: $0.date) })
        // Labels are M T W T F S S — find the Monday of this week.
        let today = cal.startOfDay(for: referenceDate)
        let weekdayIndex = cal.component(.weekday, from: today) // 1=Sun, 2=Mon, ..., 7=Sat
        let offsetToMonday = (weekdayIndex == 1) ? -6 : -(weekdayIndex - 2)
        guard let monday = cal.date(byAdding: .day, value: offsetToMonday, to: today) else {
            return Array(repeating: false, count: 7)
        }
        return (0..<7).map { offset in
            guard let day = cal.date(byAdding: .day, value: offset, to: monday) else { return false }
            return days.contains(cal.startOfDay(for: day))
        }
    }

    private var photoGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("THIS WEEK'S PHOTOS")
                    .sectionLabel()
                    .foregroundStyle(.white.opacity(0.4))
                Spacer()
                Text("\(photos.count)")
                    .font(BrandTypography.body(11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.5))
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
                ForEach(Array(photos.prefix(9).enumerated()), id: \.element.id) { _, reflection in
                    photoTile(for: reflection)
                }
                ForEach(0..<max(0, 6 - photos.count), id: \.self) { _ in
                    emptyPhotoSlot
                }
            }
        }
    }

    private func photoTile(for reflection: DailyReflection) -> some View {
        Color.clear
            .aspectRatio(1, contentMode: .fill)
            .overlay {
                if let data = reflection.photoData, let ui = UIImage(data: data) {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFill()
                } else {
                    Color.white.opacity(0.05)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var emptyPhotoSlot: some View {
        Color.clear
            .aspectRatio(1, contentMode: .fill)
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.white.opacity(0.04))
                    .overlay {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white.opacity(0.2))
                    }
            }
    }

    private func favoriteCard(_ r: DailyReflection) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "star.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(BrandColors.amberBright)
                Text("FAVORITE MOMENT")
                    .sectionLabel()
                    .foregroundStyle(BrandColors.amberBright)
            }
            Text("\"\(r.memory ?? "")\"")
                .font(BrandTypography.body(15, weight: .medium))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            Text(r.date.formatted(date: .complete, time: .omitted))
                .font(BrandTypography.body(11))
                .foregroundStyle(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(BrandColors.amberBright.opacity(0.2), lineWidth: 1)
        )
    }

    private var shareButton: some View {
        let card = WeeklyShareCard(
            childName: child.name,
            daysPresent: daysPresent,
            dateRange: weekDateRange,
            favoriteMemory: favoriteReflection?.memory
        )

        return VStack(spacing: 12) {
            card
            Button {
                let renderer = ImageRenderer(content: card.frame(width: 360, height: 480))
                renderer.scale = 3
                if let img = renderer.uiImage {
                    shareImage = img
                    showShareSheet = true
                }
            } label: {
                Label("Share this week", systemImage: "square.and.arrow.up")
                    .font(BrandTypography.body(14, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(BrandGradients.primary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }
}

struct WeeklyShareCard: View {
    let childName: String
    let daysPresent: Int
    let dateRange: String
    let favoriteMemory: String?

    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 6) {
                Text("A WEEK WITH \(childName.uppercased())")
                    .font(BrandTypography.body(10, weight: .heavy))
                    .tracking(1.5)
                    .foregroundStyle(.white.opacity(0.65))
                Text(dateRange)
                    .font(BrandTypography.body(11))
                    .foregroundStyle(.white.opacity(0.5))
            }

            VStack(spacing: 4) {
                Text("\(daysPresent)/7")
                    .font(BrandTypography.display(72, weight: .heavy))
                    .foregroundStyle(.white)
                Text("days present")
                    .font(BrandTypography.body(13, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.75))
            }
            .padding(.top, 4)

            if let memory = favoriteMemory, !memory.isEmpty {
                Text("\"\(memory)\"")
                    .font(BrandTypography.body(13, weight: .medium))
                    .italic()
                    .foregroundStyle(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .padding(.horizontal, 16)
            }

            Spacer()

            Text("940saturdays.com")
                .font(BrandTypography.body(10, weight: .heavy))
                .tracking(1.5)
                .foregroundStyle(.white.opacity(0.4))
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .frame(height: 480)
        .background(BrandGradients.darkPurple, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
