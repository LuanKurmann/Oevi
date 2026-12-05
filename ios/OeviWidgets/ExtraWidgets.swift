import SwiftUI
import WidgetKit

// MARK: - Gemeinsame Zeitleiste ohne Konfiguration

struct SnapshotEntry: TimelineEntry {
  let date: Date
  let snapshot: WidgetSnapshot?
}

/// Ein Eintrag je Abfahrt und je Beginn/Ende einer Routine; Daten nur aus
/// dem Snapshot der App.
struct SnapshotProvider: TimelineProvider {
  func placeholder(in context: Context) -> SnapshotEntry { SnapshotEntry(date: .now, snapshot: nil) }

  func getSnapshot(in context: Context, completion: @escaping (SnapshotEntry) -> Void) {
    completion(SnapshotEntry(date: .now, snapshot: WidgetSnapshot.load()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<SnapshotEntry>) -> Void) {
    let now = Date.now
    let snapshot = WidgetSnapshot.load()
    var times: [Date] = []
    for f in snapshot?.favorites ?? [] {
      times += f.upcoming(now).prefix(6).map { $0.time.addingTimeInterval(30) }
      if let change = f.window?.nextChange(after: now) { times.append(change) }
    }
    let entries = [SnapshotEntry(date: now, snapshot: snapshot)]
      + Set(times).sorted().map { SnapshotEntry(date: $0, snapshot: snapshot) }
    completion(Timeline(entries: entries, policy: .after(now.addingTimeInterval(30 * 60))))
  }
}

// MARK: - Pendeln

struct CommuteWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "ch.oevi.commute", provider: SnapshotProvider()) { entry in
      CommuteView(entry: entry)
        .containerBackground(Color("WidgetBackground"), for: .widget)
    }
    .configurationDisplayName("widget_commute_name")
    .description("widget_commute_description")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}

struct CommuteView: View {
  let entry: SnapshotEntry

  private var lang: String? { entry.snapshot?.lang }

  var body: some View {
    if let routine = entry.snapshot?.activeRoutine(entry.date) {
      active(routine)
    } else {
      idle()
    }
  }

  private func active(_ routine: WidgetFavorite) -> some View {
    let light = Light.of(routine, now: entry.date)
    let next = routine.routineDepartures(entry.date).first { $0.cancelled != true }
    return VStack(alignment: .leading, spacing: 6) {
      Text([routine.emoji, routine.title].compactMap { $0 }.joined(separator: " "))
        .font(.headline).lineLimit(1)
      HStack(spacing: 6) {
        Circle().fill(color(light)).frame(width: 12, height: 12)
        Text(widgetText(label(light), lang)).font(.caption.weight(.bold)).lineLimit(2)
      }
      if let next {
        HStack(spacing: 6) {
          Text(next.line)
            .font(.caption.weight(.bold)).foregroundStyle(.white)
            .padding(.horizontal, 6).padding(.vertical, 2)
            .background(Color(hex: next.color), in: RoundedRectangle(cornerRadius: 6))
          Text(next.destination).font(.subheadline).lineLimit(1)
        }
        HStack(alignment: .lastTextBaseline, spacing: 6) {
          if next.time.timeIntervalSince(entry.date) < 3600 {
            Text(next.time, style: .timer).font(.title.weight(.bold).monospacedDigit())
              .foregroundStyle(Color("WidgetAccent"))
          } else {
            Text(next.time.formatted(date: .omitted, time: .shortened)).font(.title.weight(.bold))
          }
          if let delay = next.delay, delay > 0 {
            Text("+\(delay)′").font(.caption.weight(.bold)).foregroundStyle(Color("WidgetWarning"))
          }
        }
      }
      Spacer(minLength: 0)
      if let window = routine.window {
        Text(widgetText("widget_commute_until %@", lang, window.end(on: entry.date).formatted(date: .omitted, time: .shortened)))
          .font(.caption2).foregroundStyle(.secondary)
      }
    }
    .widgetURL(URL(string: "oevi://open/heute/haltestelle/\(routine.linkStopId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed.subtracting(["/"])) ?? "")"))
  }

  private func idle() -> some View {
    VStack(spacing: 8) {
      Image("widget_oevi_sleeping").resizable().scaledToFit().frame(width: 36, height: 36)
        .accessibilityHidden(true)
      if let next = entry.snapshot?.nextRoutine(entry.date) {
        Text([next.0.emoji, next.0.title].compactMap { $0 }.joined(separator: " ")).font(.headline)
        Text(widgetText(
          "widget_commute_next %@ %@", lang,
          next.1.formatted(.dateTime.weekday(.abbreviated)),
          next.1.formatted(date: .omitted, time: .shortened)
        ))
        .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
      } else {
        Text(widgetText("widget_commute_none", lang))
          .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .widgetURL(URL(string: "oevi://open/mehr/routinen"))
  }

  private func color(_ light: Light) -> Color {
    switch light {
    case .green: return Color("WidgetOk")
    case .yellow: return Color("WidgetWarning")
    case .red: return Color("WidgetDanger")
    case .unknown: return .secondary
    }
  }

  private func label(_ light: Light) -> String {
    switch light {
    case .green: return "widget_light_green"
    case .yellow: return "widget_light_yellow"
    case .red: return "widget_light_red"
    case .unknown: return "widget_light_unknown"
    }
  }
}

// MARK: - Störungen

struct DisruptionsWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "ch.oevi.disruptions", provider: SnapshotProvider()) { entry in
      DisruptionsView(entry: entry)
        .containerBackground(Color("WidgetBackground"), for: .widget)
    }
    .configurationDisplayName("widget_disruptions_name")
    .description("widget_disruptions_description")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}

struct DisruptionsView: View {
  let entry: SnapshotEntry
  @Environment(\.widgetFamily) private var family

  var body: some View {
    let lang = entry.snapshot?.lang
    let list = entry.snapshot?.disrupted ?? []
    VStack(alignment: .leading, spacing: 6) {
      HStack(spacing: 6) {
        Image(list.isEmpty ? "widget_oevi_happy" : (list.contains { $0.disruption!.severe } ? "widget_oevi_sad" : "widget_oevi_worried"))
          .resizable().scaledToFit().frame(width: 28, height: 28).accessibilityHidden(true)
        Text(widgetText("widget_disruptions_title", lang)).font(.headline)
      }
      if list.isEmpty {
        Spacer()
        Text(widgetText("widget_disruptions_none", lang))
          .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
          .frame(maxWidth: .infinity)
        Spacer()
      } else {
        ForEach(list.prefix(family == .systemSmall ? 2 : 3)) { f in
          VStack(alignment: .leading, spacing: 1) {
            Text([f.emoji, f.title].compactMap { $0 }.joined(separator: " "))
              .font(.caption.weight(.bold)).lineLimit(1)
            Text(f.disruption!.title).font(.caption)
              .foregroundStyle(Color(f.disruption!.severe ? "WidgetDanger" : "WidgetWarning"))
              .lineLimit(2)
          }
          .padding(6)
          .frame(maxWidth: .infinity, alignment: .leading)
          .background(Color("WidgetWarning").opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
        }
        Spacer(minLength: 0)
      }
    }
    .widgetURL(URL(string: "oevi://open/stoerungen"))
  }
}
