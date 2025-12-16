import WidgetKit
import SwiftUI

// MARK: - Timeline Provider
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        let icons = SharedDefaults.loadIconsToFill()
        let total = SharedDefaults.loadTotalIcons()
        return SimpleEntry(date: Date(), iconsToFill: icons, totalIcons: total)
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let icons = SharedDefaults.loadIconsToFill()
        let total = SharedDefaults.loadTotalIcons()
        completion(SimpleEntry(date: Date(), iconsToFill: icons, totalIcons: total))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> ()) {
        let currentDate = Date()
        let icons = SharedDefaults.loadIconsToFill()
        let total = SharedDefaults.loadTotalIcons()

        let entry = SimpleEntry(date: currentDate, iconsToFill: icons, totalIcons: total)
        let timeline = Timeline(entries: [entry], policy: .never)
        completion(timeline)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let iconsToFill: Int
    let totalIcons: Int
}

struct HotDogTrackerWidgetEntryView: View {
    let entry: SimpleEntry

    private var endDateText: String {
        switch entry.totalIcons {
        case 31: return "31"
        default: return "30"
        }
    }

    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 15) {
                HStack {
                    HeaderSectionView()
                        .frame(width: 220, height: 86)
                        .offset(x: 94, y: 20)
                }
                .padding(.top, 16)
                .padding(.bottom, 14)

                DividerAndDateSectionView(
                    daysLeft: max(0, entry.totalIcons - entry.iconsToFill),
                    startDate: "01",
                    endDate: endDateText
                )

                VStack {
                    TrackerGridView(
                        iconsToFill: entry.iconsToFill,
                        totalIcons: entry.totalIcons,
                        columns: Array(repeating: .init(.flexible(), spacing: 10), count: 6)
                    )
                    Spacer()
                }
            }
            .padding(.bottom, 20.46)
        }
    }
}

struct HeaderSectionView: View {
    var body: some View {
        VStack(alignment: .trailing, spacing: -10) {
            Text("Christmas")
                .font(.custom("Inter Tight Medium", size: 48))
                .foregroundColor(.black)
                .kerning(-0.3)

            HStack(spacing: 6) {
                Image("Vector 81")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 40, height: 40)
                    .foregroundColor(.black)

                Text("mood")
                    .font(.custom("Inter Tight Medium", size: 48))
                    .foregroundColor(.black)
            }
        }
    }
}

struct HotDogTrackerWidget: Widget {
    let kind: String = "HotDogTrackerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                HotDogTrackerWidgetEntryView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                HotDogTrackerWidgetEntryView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

#Preview(as: .systemSmall) {
    HotDogTrackerWidget()
} timeline: {
    SimpleEntry(date: .now, iconsToFill: 9, totalIcons: 24)
}
