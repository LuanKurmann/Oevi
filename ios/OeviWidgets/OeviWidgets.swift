import AppIntents
import SwiftUI
import WidgetKit

// MARK: - Auswahl der Lieblingshaltestelle

struct FavoriteEntity: AppEntity {
  static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "widget_favorite")
  static var defaultQuery = FavoriteQuery()

  let id: String
  let title: String

  var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(title)") }
}

struct FavoriteQuery: EntityQuery {
  private var all: [FavoriteEntity] {
    (WidgetSnapshot.load()?.favorites ?? []).map {
      let name = [$0.emoji, $0.title].compactMap { $0 }.joined(separator: " ")
      let lang = WidgetSnapshot.load()?.lang
      return FavoriteEntity(
        id: $0.id,
        title: $0.window == nil ? name : widgetText("widget_routine %@", lang, name)
      )
    }
  }

  func entities(for identifiers: [String]) async throws -> [FavoriteEntity] {
    all.filter { identifiers.contains($0.id) }
  }

  func suggestedEntities() async throws -> [FavoriteEntity] { all }
}

struct SelectFavoriteIntent: WidgetConfigurationIntent {
  static var title: LocalizedStringResource = "widget_configure_title"
  @Parameter(title: "widget_favorite") var favorite: FavoriteEntity?
}

// MARK: - Zeitleiste

struct DeparturesEntry: TimelineEntry {
  let date: Date
  let favorite: WidgetFavorite?
  let hasFavorites: Bool
  var language: String? = nil
}

struct DeparturesProvider: AppIntentTimelineProvider {
  func placeholder(in context: Context) -> DeparturesEntry {
    DeparturesEntry(date: .now, favorite: nil, hasFavorites: true)
  }

  func snapshot(for configuration: SelectFavoriteIntent, in context: Context) async -> DeparturesEntry {
    entry(configuration, at: .now)
  }

  /// Ein Eintrag je Abfahrt (danach rutscht die Liste nach), keine eigenen
  /// API-Abfragen: Neue Daten kommen nur über die App.
  func timeline(for configuration: SelectFavoriteIntent, in context: Context) async -> Timeline<DeparturesEntry> {
    let now = Date.now
    let first = entry(configuration, at: now)
    var times = (first.favorite?.upcoming(now) ?? []).prefix(6).map { $0.time.addingTimeInterval(30) }
    // Routinen beginnen und enden: dann wechselt „Automatisch“ den Inhalt.
    times += (WidgetSnapshot.load()?.favorites ?? []).compactMap { $0.window?.nextChange(after: now) }
    let entries = [first] + Set(times).sorted().map { entry(configuration, at: $0) }
    return Timeline(entries: entries, policy: .after(now.addingTimeInterval(30 * 60)))
  }

  private func entry(_ configuration: SelectFavoriteIntent, at date: Date) -> DeparturesEntry {
    let snapshot = WidgetSnapshot.load()
    return DeparturesEntry(
      date: date,
      favorite: snapshot?.favorite(configuration.favorite?.id, now: date),
      hasFavorites: !(snapshot?.favorites.isEmpty ?? true),
      language: snapshot?.lang
    )
  }
}

// MARK: - Widget

@main
struct OeviWidgetsBundle: WidgetBundle {
  var body: some Widget {
    DeparturesWidget()
    CommuteWidget()
    DisruptionsWidget()
  }
}

struct DeparturesWidget: Widget {
  var body: some WidgetConfiguration {
    AppIntentConfiguration(
      kind: "ch.oevi.departures",
      intent: SelectFavoriteIntent.self,
      provider: DeparturesProvider()
    ) { entry in
      DeparturesView(entry: entry)
        .containerBackground(Color("WidgetBackground"), for: .widget)
    }
    .configurationDisplayName("widget_name")
    .description("widget_description")
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
  }
}
