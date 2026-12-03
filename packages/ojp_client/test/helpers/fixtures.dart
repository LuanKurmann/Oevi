import 'dart:io';

/// Liest eine Fixture aus `test/fixtures/`.
String fixture(String name) => File('test/fixtures/$name').readAsStringSync();
