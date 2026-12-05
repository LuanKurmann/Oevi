import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Warnungen per Webhook (z. B. Slack, Discord, Mattermost, ntfy mit JSON).
/// Dieselbe Warnung kommt höchstens einmal je Zeitraum (`every`).
final class Alerts {
  new({required this.webhook, required this._client, required this._clock});

  final Uri? webhook;
  final http.Client _client;
  final DateTime Function() _clock;
  final Map<String, DateTime> _sent = {};

  /// Zuletzt gesendete Warnungen (für `/stats`).
  final List<String> recent = [];

  /// Sendet [message] unter [key], falls nicht innerhalb von [every]
  /// schon gesendet. Liefert `true`, wenn gesendet (bzw. ohne Webhook:
  /// nur vermerkt).
  Future<bool> notify(
    String key,
    String message, {
    Duration every = const Duration(hours: 1),
  }) async {
    final now = _clock();
    final last = _sent[key];
    if (last != null && now.difference(last) < every) return false;
    _sent[key] = now;
    recent.insert(0, '${now.toUtc().toIso8601String()} $message');
    if (recent.length > 20) recent.removeLast();
    final url = webhook;
    if (url == null) return true;
    try {
      await _client
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            // „text“ für Slack/Mattermost, „content“ für Discord.
            body: jsonEncode({'text': message, 'content': message}),
          )
          .timeout(const Duration(seconds: 5));
    } on Object {
      // Warnungen dürfen den Betrieb nie stören.
    }
    return true;
  }
}
