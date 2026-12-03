/// Vereinfacht einen Haltestellennamen für den Vergleich: klein, ohne
/// Akzente und Satzzeichen („Zürich, Bellevue“ → `zurich bellevue`).
String normalizeStopName(String input) {
  const replacements = {
    'ä': 'a',
    'à': 'a',
    'â': 'a',
    'á': 'a',
    'ö': 'o',
    'ô': 'o',
    'ó': 'o',
    'ò': 'o',
    'ü': 'u',
    'ù': 'u',
    'û': 'u',
    'ú': 'u',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'ï': 'i',
    'î': 'i',
    'í': 'i',
    'ì': 'i',
    'ç': 'c',
    'ß': 'ss',
  };
  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    final mapped = replacements[char] ?? char;
    buffer.write(RegExp('[a-z0-9]').hasMatch(mapped) ? mapped : ' ');
  }
  return buffer.toString().split(' ').where((t) => t.isNotEmpty).join(' ');
}

/// Wie gut passt [query] zu [name]? `null` = gar nicht, sonst kleiner ist
/// besser. Jedes Suchwort muss den Anfang eines Namensworts treffen, bei
/// längeren Wörtern wird ein Tippfehler toleriert.
int? matchScore(String name, String query) {
  final nameTokens = normalizeStopName(name).split(' ');
  final queryTokens = normalizeStopName(query).split(' ')
    ..removeWhere((t) => t.isEmpty);
  if (queryTokens.isEmpty) return null;
  var score = 0;
  for (final q in queryTokens) {
    int? best;
    for (final (i, t) in nameTokens.indexed) {
      final int? s;
      if (t == q) {
        s = 0;
      } else if (t.startsWith(q)) {
        s = 1;
      } else if (q.length >= 4 && _typoPrefix(t, q)) {
        s = 3;
      } else {
        s = null;
      }
      if (s != null) {
        final weighted = s + i;
        if (best == null || weighted < best) best = weighted;
      }
    }
    if (best == null) return null;
    score += best;
  }
  return score;
}

/// Beginnt [token] mit [query], bis auf einen Tippfehler (vertauscht,
/// fehlend oder zu viel)?
bool _typoPrefix(String token, String query) {
  for (var len = query.length - 1; len <= query.length + 1; len++) {
    if (len < 1 || len > token.length) continue;
    if (_editDistance(token.substring(0, len), query) <= 1) return true;
  }
  return false;
}

/// Levenshtein-Distanz (klein gehalten, Wörter sind kurz).
int _editDistance(String a, String b) {
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      cur[j] = [
        prev[j] + 1,
        cur[j - 1] + 1,
        prev[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
    }
    prev = cur;
  }
  return prev[b.length];
}
