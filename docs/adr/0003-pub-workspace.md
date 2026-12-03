# ADR 0003: Pub-Workspace mit eigenem `ojp_client`-Paket

**Status:** angenommen (Phase 0)

**Kontext:** Der Zugriff auf OJP 2.0 (XML) ist umfangreich und soll ohne Flutter testbar sein. Er soll auch später in einem Mini-Proxy wiederverwendet werden können.

**Entscheid:** `packages/ojp_client` ist ein reines Dart-Paket im selben Repository (Pub-Workspace, `resolution: workspace`). Es kennt weder Flutter noch Riverpod. Die App übersetzt dessen Exceptions in fachliche `Failure`s (`lib/core/network/ojp_failure_mapper.dart`).

**Folgen:** Es gibt nur ein Lockfile. Versionen gemeinsamer Abhängigkeiten (`xml`, `test`) müssen zu Flutter passen (z. B. `xml < 8` wegen `flutter_svg`). Das Paket hat ein eigenes, strengeres Coverage-Gate (≥ 95 %).
