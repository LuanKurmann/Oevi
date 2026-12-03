import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/features/oevi_world/domain/drive_path.dart';

void main() {
  const d = OeviDrive.cycle / 4000;
  List<(double, DrivePose)> sample() => [
    for (var i = 0; i < 4000; i++) (i * d, OeviDrive.poseAt(i * d)),
  ];

  test('Zyklus: einfahren, halten, ausfahren, Pause', () {
    expect(OeviDrive.poseAt(0).x, OeviDrive.startX);
    expect(OeviDrive.poseAt(0).velocity, OeviDrive.cruiseSpeed);

    final halt = OeviDrive.poseAt(OeviDrive.standing);
    expect(halt.x, OeviDrive.stopX);
    expect(halt.moving, isFalse);

    expect(OeviDrive.poseAt(OeviDrive.goneTime + 0.1).x, OeviDrive.endX);
    expect(OeviDrive.cycle, closeTo(14, 0.5));
  });

  test('Position ist stetig, nur vorwärts, ohne Sprünge', () {
    var last = OeviDrive.poseAt(0).x;
    for (final (t, pose) in sample().skip(1)) {
      expect(pose.x, greaterThanOrEqualTo(last - 1e-9), reason: 't=$t');
      expect(pose.x - last, lessThan(OeviDrive.cruiseSpeed * d * 1.01));
      last = pose.x;
    }
  });

  test('kommt genau am Halt mit Geschwindigkeit 0 an', () {
    final justBefore = OeviDrive.poseAt(OeviDrive.arriveTime - 1e-6);
    expect(justBefore.x, closeTo(OeviDrive.stopX, 1e-3));
    expect(justBefore.velocity, closeTo(0, 1e-3));
  });

  test('Geschwindigkeit ändert sich höchstens mit der Beschleunigung', () {
    var last = OeviDrive.poseAt(0);
    for (final (t, pose) in sample().skip(1)) {
      if (t > OeviDrive.goneTime) break;
      expect(
        (pose.velocity - last.velocity).abs(),
        lessThanOrEqualTo(OeviDrive.acceleration * d + 1e-6),
        reason: 't=$t',
      );
      last = pose;
    }
  });

  test('nickt beim Bremsen nach vorn und beim Anfahren nach hinten', () {
    final braking = OeviDrive.poseAt(OeviDrive.arriveTime - 0.3);
    final starting = OeviDrive.poseAt(OeviDrive.departTime + 0.5);
    expect(braking.pitch, greaterThan(0.005));
    expect(starting.pitch, lessThan(-0.005));
    for (final (_, pose) in sample()) {
      expect(pose.pitch.abs(), lessThan(0.02));
    }
  });

  test('wippt nach dem Halt nach und kommt zur Ruhe', () {
    final first = OeviDrive.poseAt(OeviDrive.arriveTime + 0.001).pitch;
    final later = OeviDrive.poseAt(OeviDrive.arriveTime + 0.28).pitch;
    final calm = OeviDrive.poseAt(OeviDrive.arriveTime + 2.5).pitch;
    expect(first, greaterThan(0));
    expect(later, lessThan(0), reason: 'schwingt zurück');
    expect(calm.abs(), lessThan(first.abs() * 0.01));
  });

  test('Räder rollen passend zur Strecke', () {
    final a = OeviDrive.poseAt(0.5);
    final b = OeviDrive.poseAt(1.5);
    expect(
      b.wheelAngle - a.wheelAngle,
      closeTo((b.x - a.x) / OeviDrive.wheelRadius, 1e-9),
    );
    final halt1 = OeviDrive.poseAt(OeviDrive.arriveTime + 0.5);
    final halt2 = OeviDrive.poseAt(OeviDrive.departTime - 0.1);
    expect(halt1.wheelAngle, halt2.wheelAngle);
  });

  test('Schienenstösse nur während der Fahrt, höchstens 0,7', () {
    var bumps = 0;
    for (final (_, pose) in sample()) {
      expect(pose.bob, inInclusiveRange(-0.7, 0));
      if (!pose.moving) expect(pose.bob, 0);
      if (pose.bob < -0.1) bumps++;
    }
    expect(bumps, greaterThan(10));
  });

  test('Funken nur bei schneller Fahrt', () {
    final sparks = sample().where((s) => s.$2.spark).toList();
    expect(sparks, isNotEmpty);
    for (final (_, pose) in sparks) {
      expect(pose.velocity, greaterThan(OeviDrive.cruiseSpeed / 2));
    }
  });

  test('Zeit wird in den Zyklus gefaltet', () {
    const t = OeviDrive.arriveTime - 0.5;
    final base = OeviDrive.poseAt(t);
    for (final shifted in [t + OeviDrive.cycle, t - OeviDrive.cycle]) {
      final pose = OeviDrive.poseAt(shifted);
      expect(pose.x, closeTo(base.x, 1e-6));
      expect(pose.pitch, closeTo(base.pitch, 1e-9));
    }
    expect(OeviDrive.phaseOf(-1), closeTo(OeviDrive.cycle - 1, 1e-9));
  });

  test('isStanding nur am Halt', () {
    expect(OeviDrive.isStanding(OeviDrive.standing), isTrue);
    expect(OeviDrive.isStanding(1), isFalse);
    expect(OeviDrive.isStanding(OeviDrive.departTime + 0.1), isFalse);
  });

  test('DrivePose Gleichheit und toString', () {
    const a = DrivePose(
      x: 1,
      velocity: 2,
      pitch: 0,
      bob: 0,
      wheelAngle: math.pi,
      spark: false,
    );
    const b = DrivePose(
      x: 1,
      velocity: 2,
      pitch: 0,
      bob: 0,
      wheelAngle: math.pi,
      spark: false,
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a.toString(), contains('x: 1.0'));
  });
}
