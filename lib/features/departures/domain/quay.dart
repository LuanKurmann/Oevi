/// Ist [estimated] ein anderes Gleis bzw. eine andere Kante als [planned]?
///
/// Echte Fahrplandaten präzisieren oft nur: geplant `41/42`, prognostiziert
/// `42`, oder geplant `7`, prognostiziert `7AB` (Sektoren). Das ist keine
/// Gleisänderung. Verglichen werden darum die Gleisnummern ohne Sektoren.
bool isQuayChange(String planned, String estimated) {
  final p = _bases(planned);
  final e = _bases(estimated);
  if (p.isEmpty || e.isEmpty) return planned.trim() != estimated.trim();
  return !e.every(p.contains);
}

Set<String> _bases(String quay) => {
  for (final part in quay.toUpperCase().split('/'))
    if (part.trim().isNotEmpty) _base(part.trim()),
};

/// `1A-D` → `1`, `7AB` → `7`, Kante `B` → `B`.
String _base(String part) => RegExp(r'^\d+').firstMatch(part)?.group(0) ?? part;
