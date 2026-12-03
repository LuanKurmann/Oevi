import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/features/oevi_world/domain/drive_path.dart';

void main() {
  test('Zyklus: einfahren, halten, ausfahren, Pause', () {
    final start = OeviDrive.poseAt(0);
    expect(start.x, OeviDrive.startX);
    expect(start.moving, isTrue);

    final halt = OeviDrive.poseAt(0.4);
    expect(halt, const DrivePose(x: OeviDrive.stopX, bob: 0, moving: false));

    final leaving = OeviDrive.poseAt(0.7);
    expect(leaving.moving, isTrue);
    expect(leaving.x, greaterThan(OeviDrive.stopX));

    expect(
      OeviDrive.poseAt(0.9),
      const DrivePose(x: OeviDrive.endX, bob: 0, moving: false),
    );
  });

  test('Bewegung ist stetig und nur vorwärts', () {
    var last = OeviDrive.poseAt(0).x;
    for (var i = 1; i <= 1000; i++) {
      final x = OeviDrive.poseAt(i / 1000 * 0.9999).x;
      expect(x, greaterThanOrEqualTo(last - 1e-9));
      expect(x - last, lessThan(5), reason: 'kein Sprung bei ${i / 1000}');
      last = x;
    }
  });

  test('beim Ankommen und Abfahren genau am Halt', () {
    expect(
      OeviDrive.poseAt(OeviDrive.arriveEnd - 1e-9).x,
      closeTo(OeviDrive.stopX, 1e-3),
    );
    expect(OeviDrive.poseAt(OeviDrive.departStart).x, OeviDrive.stopX);
  });

  test('Ruckeln nur während der Fahrt und höchstens 1,2', () {
    for (var i = 0; i < 200; i++) {
      final pose = OeviDrive.poseAt(i / 200);
      expect(pose.bob, inInclusiveRange(-1.2, 0));
      if (!pose.moving) expect(pose.bob, 0);
    }
  });

  test('ausserhalb des Bildes am Anfang und Ende', () {
    expect(OeviDrive.startX + OeviDrive.width, lessThan(0));
    expect(OeviDrive.endX, greaterThan(OeviDrive.sceneWidth));
  });

  test('Zeit wird in den Zyklus gefaltet', () {
    expect(OeviDrive.poseAt(1.4), OeviDrive.poseAt(0.4));
    expect(OeviDrive.poseAt(-0.6), OeviDrive.poseAt(0.4));
  });

  test('isStanding nur am Halt', () {
    expect(OeviDrive.isStanding(OeviDrive.standing), isTrue);
    expect(OeviDrive.isStanding(0.1), isFalse);
    expect(OeviDrive.isStanding(0.6), isFalse);
    expect(OeviDrive.isStanding(1.4), isTrue);
  });

  test('DrivePose Gleichheit und toString', () {
    const a = DrivePose(x: 1, bob: 0, moving: true);
    expect(a.hashCode, const DrivePose(x: 1, bob: 0, moving: true).hashCode);
    expect(a, isNot(const DrivePose(x: 1, bob: 0, moving: false)));
    expect(a.toString(), contains('moving: true'));
  });
}
