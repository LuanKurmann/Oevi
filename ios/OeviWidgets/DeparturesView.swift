import SwiftUI
import WidgetKit

/// Darstellung wie das Android-Widget: Övi, Favorit, Störung, Abfahrten.
struct DeparturesView: View {
  let entry: DeparturesEntry
  @Environment(\.widgetFamily) private var family

  private var rows: Int {
    switch family {
    case .systemSmall: return 2
    case .systemLarge: return 6
    default: return 4
    }
  }

  var body: some View {
    let favorite = entry.favorite
    let departures = Array(favorite?.upcoming(entry.date).prefix(rows) ?? [])
    VStack(alignment: .leading, spacing: 6) {
      header(favorite)
      if let disruption = favorite?.disruption, family != .systemSmall {
        Text(disruption.title)
          .font(.caption.weight(.semibold))
          .foregroundStyle(Color("WidgetWarning"))
          .lineLimit(1)
          .padding(.horizontal, 8)
          .padding(.vertical, 4)
          .frame(maxWidth: .infinity, alignment: .leading)
          .background(Color("WidgetWarning").opacity(0.15), in: Capsule())
      }
      if favorite == nil {
        Spacer()
        Text(widgetText(entry.hasFavorites ? "widget_no_departures" : "widget_no_favorites", entry.language))
          .font(.footnote)
          .foregroundStyle(.secondary)
          .multilineTextAlignment(.center)
          .frame(maxWidth: .infinity)
        Spacer()
      } else if departures.isEmpty {
        Spacer()
        Text(widgetText("widget_no_departures", entry.language)).font(.footnote).foregroundStyle(.secondary)
          .frame(maxWidth: .infinity)
        Spacer()
      } else {
        ForEach(Array(departures.enumerated()), id: \.element) { index, departure in
          DepartureRow(
            departure: departure, countdown: index == 0,
            compact: family == .systemSmall, language: entry.language
          )
        }
        Spacer(minLength: 0)
      }
    }
    .widgetURL(favorite.flatMap(deepLink))
  }

  private func header(_ favorite: WidgetFavorite?) -> some View {
    HStack(spacing: 8) {
      Image("widget_oevi_\(Mood.of(favorite, now: entry.date).rawValue)")
        .resizable()
        .scaledToFit()
        .frame(width: 32, height: 32)
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: 0) {
        Text([favorite?.emoji, favorite?.title ?? "Övi"].compactMap { $0 }.joined(separator: " "))
          .font(.headline)
          .lineLimit(1)
        if let favorite {
          subtitle(favorite)
            .font(.caption)
            .foregroundStyle(.secondary)
            .lineLimit(1)
        }
      }
    }
  }

  private func subtitle(_ favorite: WidgetFavorite) -> Text {
    let time = favorite.updatedAt?.formatted(date: .omitted, time: .shortened) ?? "–"
    let stand = favorite.isOutdated(entry.date)
      ? Text(widgetText("widget_stale %@", entry.language, time)).foregroundColor(Color("WidgetWarning"))
      : Text(widgetText("widget_updated %@", entry.language, time))
    if family == .systemSmall || favorite.stopName == favorite.title { return stand }
    return Text("\(favorite.stopName) · ") + stand
  }

  private func deepLink(_ favorite: WidgetFavorite) -> URL? {
    let id = favorite.linkStopId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed.subtracting(["/"]))
    return id.flatMap { URL(string: "oevi://open/heute/haltestelle/\($0)") }
  }
}

private struct DepartureRow: View {
  let departure: WidgetDeparture
  let countdown: Bool
  let compact: Bool
  let language: String?

  var body: some View {
    HStack(spacing: 8) {
      Text(departure.line)
        .font(.caption.weight(.bold))
        .foregroundStyle(.white)
        .lineLimit(1)
        .frame(minWidth: 36)
        .padding(.vertical, 3)
        .padding(.horizontal, 4)
        .background(Color(hex: departure.color), in: RoundedRectangle(cornerRadius: 6))
      Text(departure.destination)
        .font(.subheadline)
        .strikethrough(departure.cancelled == true)
        .lineLimit(1)
      Spacer(minLength: 4)
      if let quay = departure.quay, !compact {
        Text(quay)
          .font(.caption2)
          .padding(.horizontal, 5)
          .padding(.vertical, 1)
          .background(
            departure.quayChanged == true ? Color("WidgetWarning").opacity(0.25) : Color.secondary.opacity(0.15),
            in: Capsule()
          )
      }
      time
    }
  }

  @ViewBuilder private var time: some View {
    if departure.cancelled == true {
      Text(widgetText("widget_cancelled", language)).font(.subheadline.weight(.bold)).foregroundStyle(Color("WidgetDanger"))
    } else {
      HStack(spacing: 3) {
        if let delay = departure.delay, delay > 0 {
          Text("+\(delay)′").font(.caption.weight(.bold)).foregroundStyle(Color("WidgetWarning"))
        }
        if countdown && departure.time.timeIntervalSinceNow < 60 * 60 {
          // Zählt von selbst herunter, ohne neue Zeitleiste.
          Text(departure.time, style: .timer)
            .font(.subheadline.weight(.bold).monospacedDigit())
            .foregroundStyle(Color("WidgetAccent"))
            .multilineTextAlignment(.trailing)
            .frame(maxWidth: 56, alignment: .trailing)
        } else {
          Text(departure.time.formatted(date: .omitted, time: .shortened))
            .font(.subheadline.weight(.bold).monospacedDigit())
        }
      }
    }
  }
}

extension Color {
  /// `#RRGGBB` aus dem Snapshot.
  init(hex: String) {
    let value = UInt64(hex.dropFirst(), radix: 16) ?? 0x6B7A8F
    self.init(
      red: Double((value >> 16) & 0xFF) / 255,
      green: Double((value >> 8) & 0xFF) / 255,
      blue: Double(value & 0xFF) / 255
    )
  }
}
