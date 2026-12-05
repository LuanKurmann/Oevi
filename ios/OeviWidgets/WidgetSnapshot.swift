import Foundation

/// Snapshot der App (Format v1, `docs/widget_snapshot.schema.json`).
/// Gleiche Logik wie `WidgetSnapshot.kt` auf Android.
struct WidgetSnapshot: Decodable {
  static let version = 1

  let v: Int
  let generatedAt: Date
  let favorites: [WidgetFavorite]
  /// Sprache der App („de“, „fr“, „it“, „en“); `nil` = Systemsprache.
  let lang: String?

  /// Eintrag mit `id`. Ohne Wahl („Automatisch“): die laufende Routine,
  /// sonst der erste Favorit (wie auf Android).
  func favorite(_ id: String?, now: Date = .now) -> WidgetFavorite? {
    favorites.first { $0.id == id }
      ?? activeRoutine(now)
      ?? favorites.first { $0.window == nil }
      ?? favorites.first
  }

  /// Routine, auf die Övi gerade schaut; laufende vor baldigen.
  func activeRoutine(_ now: Date) -> WidgetFavorite? {
    favorites
      .filter { $0.window?.isWatched(now) == true }
      .sorted {
        let a = $0.window!.isRunning(now) ? 0 : 1
        let b = $1.window!.isRunning(now) ? 0 : 1
        return a != b ? a < b : $0.window!.start < $1.window!.start
      }
      .first
  }

  /// Liest den Snapshot; unbekannte Version oder kaputt → `nil`.
  static func parse(_ json: String?) -> WidgetSnapshot? {
    guard let data = json?.data(using: .utf8) else { return nil }
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .custom { d in
      let text = try d.singleValueContainer().decode(String.self)
      let iso = ISO8601DateFormatter()
      iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
      if let date = iso.date(from: text) { return date }
      iso.formatOptions = [.withInternetDateTime]
      if let date = iso.date(from: text) { return date }
      throw DecodingError.dataCorrupted(.init(codingPath: d.codingPath, debugDescription: text))
    }
    guard let snapshot = try? decoder.decode(WidgetSnapshot.self, from: data),
          snapshot.v == version else { return nil }
    return snapshot
  }

  /// Snapshot aus der App Group (vom `WidgetChannel` der App geschrieben).
  static func load() -> WidgetSnapshot? {
    parse(UserDefaults(suiteName: "group.ch.oevi.oevi")?.string(forKey: "snapshot"))
  }
}

struct WidgetDisruption: Decodable {
  let title: String
  let severe: Bool
}

/// Zeitfenster einer Routine (Ortszeit): Övi schaut ab 30 Minuten vor
/// Beginn bis zum Ende.
struct WidgetWindow: Decodable {
  /// Wochentage, 1 = Montag.
  let days: [Int]
  /// Minuten nach Mitternacht.
  let start: Int
  let end: Int
  /// Für diesen Tag pausiert (yyyy-mm-dd).
  let pausedOn: String?
  /// Ab so vielen Minuten Verspätung zeigt die Ampel Gelb.
  let delay: Int?

  static let lead = 30

  private func runsOn(_ date: Date) -> Bool {
    let calendar = Calendar.current
    // Calendar: 1 = Sonntag → 1 = Montag.
    let weekday = (calendar.component(.weekday, from: date) + 5) % 7 + 1
    let c = calendar.dateComponents([.year, .month, .day], from: date)
    let key = String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
    return days.contains(weekday) && pausedOn != key
  }

  private func minute(_ date: Date) -> Int {
    let c = Calendar.current.dateComponents([.hour, .minute], from: date)
    return c.hour! * 60 + c.minute!
  }

  func isWatched(_ now: Date) -> Bool {
    runsOn(now) && minute(now) >= start - Self.lead && minute(now) < end
  }

  func isRunning(_ now: Date) -> Bool { isWatched(now) && minute(now) >= start }

  /// Ende des Zeitfensters am Tag von `now`.
  func end(on now: Date) -> Date {
    Calendar.current.date(byAdding: .minute, value: end, to: Calendar.current.startOfDay(for: now))!
  }

  /// Nächster Beginn (ohne Vorlauf) nach `now`.
  func nextStart(after now: Date) -> Date? {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: now)
    for offset in 0...7 {
      guard let day = calendar.date(byAdding: .day, value: offset, to: today), runsOn(day),
            let t = calendar.date(byAdding: .minute, value: start, to: day), t > now
      else { continue }
      return t
    }
    return nil
  }

  /// Nächster Wechsel (Beginn – 30 min oder Ende) nach `now`.
  func nextChange(after now: Date) -> Date? {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: now)
    for offset in 0...7 {
      guard let day = calendar.date(byAdding: .day, value: offset, to: today), runsOn(day)
      else { continue }
      for m in [start - Self.lead, end] {
        if let t = calendar.date(byAdding: .minute, value: m, to: day), t > now { return t }
      }
    }
    return nil
  }
}

struct WidgetFavorite: Decodable, Identifiable {
  let id: String
  /// Nur Routinen: Haltestelle für den Link zur Tafel.
  let stopId: String?
  let window: WidgetWindow?
  let title: String
  let stopName: String
  let emoji: String?
  let updatedAt: Date?
  let stale: Bool
  let disruption: WidgetDisruption?
  let departures: [WidgetDeparture]

  /// Haltestelle für den Link zur Tafel.
  var linkStopId: String { stopId ?? id }

  /// Noch nicht abgefahrene Kurse (30 s Toleranz wie in der App).
  func upcoming(_ now: Date) -> [WidgetDeparture] {
    departures.filter { $0.time >= now.addingTimeInterval(-30) }
  }

  /// Daten älter als 30 Minuten oder als veraltet markiert.
  func isOutdated(_ now: Date) -> Bool {
    guard let updatedAt, !stale else { return true }
    return now.timeIntervalSince(updatedAt) > 30 * 60
  }
}

struct WidgetDeparture: Decodable, Hashable {
  let line: String
  let mode: String
  let color: String
  let destination: String
  let planned: Date
  let time: Date
  let delay: Int?
  let cancelled: Bool?
  let quay: String?
  let quayChanged: Bool?
  let disruption: Bool?
}

/// Övis Stimmung im Widget (wie in der App).
enum Mood: String {
  case happy, worried, sad, sleeping

  static func of(_ favorite: WidgetFavorite?, now: Date) -> Mood {
    guard let favorite, let next = favorite.upcoming(now).first else { return .sleeping }
    if next.cancelled == true || favorite.disruption?.severe == true { return .sad }
    if (next.delay ?? 0) >= 3 || favorite.disruption != nil { return .worried }
    return .happy
  }
}

/// Text in der Sprache der App statt der Systemsprache (wie auf Android).
/// Unbekannte oder fehlende Sprache → Systemsprache.
func widgetText(_ key: String, _ language: String?, _ args: CVarArg...) -> String {
  var bundle = Bundle.main
  if let language, ["de", "fr", "it", "en"].contains(language),
     let path = Bundle.main.path(forResource: language, ofType: "lproj"),
     let localized = Bundle(path: path) {
    bundle = localized
  }
  let format = bundle.localizedString(forKey: key, value: nil, table: nil)
  return args.isEmpty ? format : String(format: format, locale: Locale(identifier: language ?? "de"), arguments: args)
}

/// Ampel des Pendel-Widgets (wie Android und die Statuskarte der App).
enum Light {
  case green, yellow, red, unknown

  static func of(_ favorite: WidgetFavorite, now: Date) -> Light {
    let list = favorite.routineDepartures(now)
    if list.isEmpty { return .unknown }
    let threshold = favorite.window?.delay ?? 3
    if !list.contains(where: { $0.cancelled != true }) || list.contains(where: { $0.cancelled == true })
      || favorite.disruption?.severe == true {
      return .red
    }
    if list.contains(where: { ($0.delay ?? 0) >= threshold || $0.quayChanged == true })
      || favorite.disruption != nil {
      return .yellow
    }
    return .green
  }
}

extension WidgetFavorite {
  /// Abfahrten bis zum Ende des Zeitfensters (heute).
  func routineDepartures(_ now: Date) -> [WidgetDeparture] {
    guard let window else { return upcoming(now) }
    let end = window.end(on: now)
    return upcoming(now).filter { $0.planned < end }
  }
}

extension WidgetSnapshot {
  /// Nächste Routine, die beginnt.
  func nextRoutine(_ now: Date) -> (WidgetFavorite, Date)? {
    favorites
      .compactMap { f in f.window?.nextStart(after: now).map { (f, $0) } }
      .min { $0.1 < $1.1 }
  }

  /// Favoriten mit Störung, schwere zuerst.
  var disrupted: [WidgetFavorite] {
    favorites
      .filter { $0.window == nil && $0.disruption != nil }
      .sorted { ($0.disruption!.severe ? 0 : 1) < ($1.disruption!.severe ? 0 : 1) }
  }
}
