import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/departures/domain/departure_time.dart';
import 'package:oevi/features/stops/domain/stop.dart';

final _t0 = DateTime.utc(2026, 7, 14, 8);

Departure dep({
  String line = '9',
  TransitMode mode = TransitMode.tram,
  int inMinutes = 5,
  int? delaySeconds,
  String? quay,
  String? newQuay,
  bool cancelled = false,
  bool disruption = false,
  String destination = 'Wabern',
  String? direction,
}) {
  final planned = _t0.add(Duration(minutes: inMinutes));
  return Departure(
    id: '$line|$inMinutes',
    line: line,
    mode: mode,
    destination: destination,
    direction: direction,
    plannedTime: planned,
    estimatedTime: delaySeconds == null
        ? null
        : planned.add(Duration(seconds: delaySeconds)),
    plannedQuay: quay,
    estimatedQuay: newQuay,
    cancelled: cancelled,
    disruptionIds: disruption ? const ['s1'] : const [],
  );
}

void main() {
  group('Departure', () {
    test('Verspätung in ganzen Minuten, nie negativ', () {
      expect(dep().delayMinutes, 0);
      expect(dep().hasRealtime, isFalse);
      expect(dep(delaySeconds: 179).delayMinutes, 2);
      expect(dep(delaySeconds: -60).delayMinutes, 0);
      expect(dep(delaySeconds: 60).hasRealtime, isTrue);
      expect(
        dep(delaySeconds: 120).effectiveTime,
        _t0.add(const Duration(minutes: 7)),
      );
    });

    test('Gleisänderung', () {
      expect(dep(quay: '7').quayChanged, isFalse);
      expect(dep(quay: '7', newQuay: '7').quayChanged, isFalse);
      expect(dep(quay: '7', newQuay: '8').quayChanged, isTrue);
      // Echte Daten: Präzisierung bzw. Sektoren sind keine Änderung.
      expect(dep(quay: '41/42', newQuay: '42').quayChanged, isFalse);
      expect(dep(quay: '7', newQuay: '7AB').quayChanged, isFalse);
      expect(dep(quay: '2', newQuay: '1A-D').quayChanged, isTrue);
      expect(dep(quay: '43/44', newQuay: '44/45').quayChanged, isTrue);
      expect(dep(quay: '/', newQuay: '/').quayChanged, isFalse);
      expect(dep(quay: '/', newQuay: 'C').quayChanged, isTrue);
      expect(dep(quay: '7', newQuay: '8').quay, '8');
      expect(dep(newQuay: '8').quayChanged, isFalse);
    });

    test('ist weg nach einer halben Minute', () {
      final d = dep(inMinutes: 0);
      expect(d.hasLeft(_t0.add(const Duration(seconds: 29))), isFalse);
      expect(d.hasLeft(_t0.add(const Duration(seconds: 31))), isTrue);
    });

    test('JSON hin und zurück', () {
      for (final d in [
        dep(),
        dep(
          delaySeconds: 90,
          quay: '7',
          newQuay: '8',
          cancelled: true,
          disruption: true,
          mode: TransitMode.train,
          direction: 'R',
        ),
      ]) {
        final back = Departure.fromJson(d.toJson());
        expect(back, d);
        expect(back.hashCode, d.hashCode);
      }
      expect(dep().toString(), contains('9 → Wabern'));
    });

    test('unvollständiges JSON wirft FormatException', () {
      expect(
        () => Departure.fromJson(const {'id': 'x'}),
        throwsFormatException,
      );
      expect(
        () => Departure.fromJson(const {
          'id': 'x',
          'line': '9',
          'planned': 'kaputt',
          'to': 'A',
        }),
        throwsFormatException,
      );
    });
  });

  group('Anzeigezeit', () {
    test('jetzt, Countdown, Uhrzeit', () {
      expect(departureTime(dep(inMinutes: 0), _t0), isA<DepartsNow>());
      expect(
        departureTime(dep(inMinutes: 0), _t0.add(const Duration(minutes: 2))),
        isA<DepartsNow>(),
      );
      final soon = departureTime(
        dep(inMinutes: 1),
        _t0.add(const Duration(seconds: 25)),
      );
      expect((soon as DepartsIn).minutes, 1);
      final mid = departureTime(dep(inMinutes: 14), _t0);
      expect((mid as DepartsIn).minutes, 14);
      expect((departureTime(dep(inMinutes: 59), _t0) as DepartsIn).minutes, 59);
      final later = departureTime(dep(inMinutes: 75), _t0);
      expect(
        (later as DepartsAt).time,
        _t0.add(const Duration(minutes: 75)).toLocal(),
      );
    });

    test('Countdown zählt die Verspätung mit', () {
      final d = dep(inMinutes: 3, delaySeconds: 240);
      expect((departureTime(d, _t0) as DepartsIn).minutes, 7);
    });

    test('kurz vor Abfahrt mindestens 1 Minute', () {
      final d = dep(inMinutes: 1);
      final t = departureTime(d, _t0.add(const Duration(seconds: 29)));
      expect((t as DepartsIn).minutes, 1);
    });
  });

  group('DepartureBoard', () {
    final board = DepartureBoard(
      stopId: '1',
      fetchedAt: _t0,
      departures: [
        dep(inMinutes: 0),
        dep(inMinutes: 10, line: '7'),
      ],
    );

    test('JSON hin und zurück', () {
      final back = DepartureBoard.fromJson(board.toJson());
      expect(back, board);
      expect(back.hashCode, board.hashCode);
      expect(
        () => DepartureBoard.fromJson(const {'stop': '1'}),
        throwsFormatException,
      );
    });

    test('kommende Abfahrten und veralteter Stand', () {
      final later = board.upcoming(_t0.add(const Duration(minutes: 2)));
      expect(later.departures.map((d) => d.line), ['7']);
      expect(board.isStale, isFalse);
      final stale = board.asStale(Failure.offline);
      expect(stale.isStale, isTrue);
      expect(stale.staleBecause, Failure.offline);
      expect(stale.upcoming(_t0).staleBecause, Failure.offline);
      expect(stale, isNot(board));
    });
  });

  group('DepartureFilter', () {
    final list = [
      dep(),
      dep(line: 'S1', mode: TransitMode.sbahn),
      dep(line: '10', mode: TransitMode.bus),
    ];

    test('ohne Filter alles', () {
      expect(DepartureFilter.none.isActive, isFalse);
      expect(DepartureFilter.none.apply(list), list);
    });

    test('nach Verkehrsmittel und Linie', () {
      final tramAndBus = DepartureFilter.none
          .toggleMode(TransitMode.tram)
          .toggleMode(TransitMode.bus);
      expect(tramAndBus.apply(list).map((d) => d.line), ['9', '10']);
      expect(
        tramAndBus.toggleMode(TransitMode.bus).apply(list).map((d) => d.line),
        ['9'],
      );
      final line = DepartureFilter.none.toggleLine('S1');
      expect(line.isActive, isTrue);
      expect(line.apply(list).single.line, 'S1');
      expect(line.toggleLine('S1'), DepartureFilter.none);
    });

    test('JSON hin und zurück, Gleichheit ohne Reihenfolge', () {
      const f = DepartureFilter(
        modes: {TransitMode.tram, TransitMode.bus},
        lines: {'9'},
      );
      expect(DepartureFilter.fromJson(f.toJson()), f);
      expect(
        f,
        const DepartureFilter(
          modes: {TransitMode.bus, TransitMode.tram},
          lines: {'9'},
        ),
      );
      expect(f.hashCode, DepartureFilter.fromJson(f.toJson()).hashCode);
      expect(DepartureFilter.fromJson(const {}), DepartureFilter.none);
      expect(DepartureFilter.none.toJson(), isEmpty);
    });

    test('Verkehrsmittel einer Tafel in fester Reihenfolge', () {
      expect(modesOf(list.reversed), [
        TransitMode.sbahn,
        TransitMode.tram,
        TransitMode.bus,
      ]);
    });

    group('Richtung', () {
      // Fischermätteli: Bus 17 in beide Richtungen, Tram 6 nur stadtwärts.
      final board = [
        dep(
          line: '17',
          mode: TransitMode.bus,
          destination: 'Bern Bahnhof',
          direction: 'R',
          inMinutes: 1,
        ),
        dep(
          line: '17',
          mode: TransitMode.bus,
          destination: 'Köniz Weiermatt',
          direction: 'H',
          inMinutes: 2,
        ),
        dep(line: '6', destination: 'Worb Dorf', direction: 'H', inMinutes: 3),
        dep(line: '6', destination: 'Gümligen', direction: 'H', inMinutes: 4),
        dep(line: '6', destination: 'Worb Dorf', direction: 'H'),
        dep(
          line: '17',
          mode: TransitMode.bus,
          destination: 'Bern Bahnhof',
          direction: 'R',
          inMinutes: 6,
        ),
        // Ohne Richtungsangabe zählt das Ziel.
        dep(
          line: 'N',
          mode: TransitMode.bus,
          destination: 'Nachtziel',
          inMinutes: 7,
        ),
      ];

      test('Schlüssel aus Linie und Richtung, sonst Ziel', () {
        expect(board.first.directionKey, '17|R');
        expect(board.last.directionKey, 'N|>Nachtziel');
      });

      test('nur Richtung Bern: Bus 17 stadtwärts und Tram 6', () {
        final f = DepartureFilter.none
            .toggleDirection('17|R')
            .toggleDirection('6|H');
        expect(f.isActive, isTrue);
        expect(f.apply(board).map((d) => '${d.line} ${d.destination}'), [
          '17 Bern Bahnhof',
          '6 Worb Dorf',
          '6 Gümligen',
          '6 Worb Dorf',
          '17 Bern Bahnhof',
        ]);
        expect(f.toggleDirection('6|H').apply(board), hasLength(2));
        expect(
          f.toggleMode(TransitMode.bus).withoutDirections(),
          DepartureFilter.none.toggleMode(TransitMode.bus),
        );
        expect(
          f.toggleDirection('17|R').toggleDirection('6|H'),
          DepartureFilter.none,
        );
      });

      test('JSON hin und zurück, Linien- und Moduswechsel behalten sie', () {
        final f = DepartureFilter.none
            .toggleDirection('6|H')
            .toggleDirection('17|R')
            .toggleLine('6')
            .toggleMode(TransitMode.tram);
        expect(f.toJson()['directions'], ['17|R', '6|H']);
        expect(DepartureFilter.fromJson(f.toJson()), f);
        expect(f.hashCode, DepartureFilter.fromJson(f.toJson()).hashCode);
        expect(f.directions, {'6|H', '17|R'});
        expect(f == f.toggleDirection('x'), isFalse);
      });

      test('Richtungen der Tafel: sortiert, Ziele nach Häufigkeit', () {
        final dirs = directionsOf(board);
        expect(dirs.map((d) => d.key), ['6|H', '17|H', '17|R', 'N|>Nachtziel']);
        final six = dirs.first;
        expect(six.line, '6');
        expect(six.mode, TransitMode.tram);
        expect(six.destinations, ['Worb Dorf', 'Gümligen']);
        expect(dirs[2].destinations, ['Bern Bahnhof']);
        // Schreibvarianten der API zählen als ein Ziel.
        final variants = directionsOf([
          dep(destination: 'Bern, Bahnhof', direction: 'H'),
          dep(destination: 'Bern Bahnhof', direction: 'H'),
          dep(destination: 'Bern Bahnhof', direction: 'H'),
          dep(destination: 'Bern Wankdorf', direction: 'H'),
        ]);
        expect(variants.single.destinations, ['Bern Bahnhof', 'Bern Wankdorf']);
        expect(
          directionsOf([dep(destination: '')]).single.destinations,
          isEmpty,
        );
      });

      test('Liniennamen natürlich sortiert', () {
        final names = ['S3', '17', 'IC 1', '6', 'B']..sort(compareLineNames);
        expect(names, ['6', '17', 'B', 'IC 1', 'S3']);
      });
    });
  });
}
