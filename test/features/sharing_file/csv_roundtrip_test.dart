import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/exceptions.dart';
import 'package:weider/features/sharing_file/data/helper/user_to_csv_row.dart';
import 'package:weider/features/sharing_file/data/helper/users_from_csv.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('weider_csv_test_');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  Future<File> writeCsv(String content) async {
    final file = File('${tempDir.path}/users.csv');
    await file.writeAsString(content, flush: true);
    return file;
  }

  group('CSV export/import round-trip', () {
    test('round-trips a clean user with subscription history', () async {
      final user = UserModel(
        id: 'u-1',
        name: 'Ahmed Ali',
        imageName: 'avatar.jpg',
        imagePath: '',
        startDate: DateTime(2026, 3, 1),
        phone: '01552483586',
        intervalTime: Intervals.threeMonth,
        price: 600,
        note: 'Morning shift',
        createdAt: DateTime(2026, 3, 1),
        updatedAt: DateTime(2026, 3, 2),
        isImageUploaded: false,
        isUserUploaded: false,
        imagePublicId: '',
        version: 2,
        subscriptions: [
          SubscriptionModel(
            startDate: DateTime(2026, 1, 1),
            intervalMonths: Intervals.month,
            price: 250,
          ),
        ],
      );

      final csvText = UserToCsvRow.toCSVFile([user]);
      final file = await writeCsv(csvText);

      final imported = await UsersFromCSV.readUsers(file);

      expect(imported.length, 1);
      final parsed = imported['u-1']!;
      expect(parsed.name, 'Ahmed Ali');
      expect(parsed.imageName, 'avatar.jpg');
      expect(parsed.startDate, DateTime(2026, 3, 1));
      expect(parsed.phone, '01552483586');
      expect(parsed.intervalTime, Intervals.threeMonth);
      expect(parsed.price, 600);
      expect(parsed.note, 'Morning shift');
      expect(parsed.version, 2);
      expect(parsed.subscriptions?.length, 1);
      expect(parsed.subscriptions!.first.price, 250);
      expect(parsed.subscriptions!.first.intervalMonths, Intervals.month);
    });

    test('empty CSV returns empty map safely', () async {
      final file = await writeCsv('');

      final imported = await UsersFromCSV.readUsers(file);
      expect(imported, isEmpty);
    });

    test(
      'null phone and note serialize cleanly as empty and round-trip as null',
      () async {
        final user = UserModel(
          id: 'u-null',
          name: 'No Notes',
          startDate: DateTime(2026, 4, 1),
          phone: null,
          intervalTime: Intervals.month,
          price: 200,
          note: null,
          createdAt: DateTime(2026, 4, 1),
          updatedAt: DateTime(2026, 4, 1),
          version: 0,
        );

        final csvText = UserToCsvRow.toCSVFile([user]);
        expect(csvText.contains(',null,'), isFalse);

        final file = await writeCsv(csvText);
        final imported = await UsersFromCSV.readUsers(file);

        expect(imported['u-null']!.phone, isNull);
        expect(imported['u-null']!.note, isNull);
      },
    );

    test('round-trips legacy "null" strings from older backups as null', () async {
      final file = await writeCsv(
        'id, name, imageName, imageUrl, startDate, endDate, phone, intervalTime, price, note, createdAt, updatedAt, isImageUploaded, isUserUploaded, imagePublicId, version\n'
        'u-legacy, Legacy, null, null, 2026-04-01, 2026-05-01, null, 1, 200, null, 2026-04-01, 2026-04-01, false, false, null, 0\n',
      );

      final imported = await UsersFromCSV.readUsers(file);
      final parsed = imported['u-legacy']!;
      expect(parsed.imageName, isNull);
      expect(parsed.imagePath, isNull);
      expect(parsed.phone, isNull);
      expect(parsed.note, isNull);
      expect(parsed.imagePublicId, isNull);
    });

    test('round-trips commas in name and note', () async {
      final user = UserModel(
        id: 'u-comma',
        name: 'Tariq, Jr.',
        startDate: DateTime(2026, 4, 1),
        phone: '01000000000',
        intervalTime: Intervals.month,
        price: 200,
        note: 'knee injury, light cardio',
        createdAt: DateTime(2026, 4, 1),
        updatedAt: DateTime(2026, 4, 1),
        version: 0,
      );

      final csvText = UserToCsvRow.toCSVFile([user]);
      final file = await writeCsv(csvText);
      final imported = await UsersFromCSV.readUsers(file);

      expect(imported['u-comma']!.name, 'Tariq, Jr.');
      expect(imported['u-comma']!.note, 'knee injury, light cardio');
    });

    test('round-trips newlines in note', () async {
      final user = UserModel(
        id: 'u-newline',
        name: 'Karim',
        startDate: DateTime(2026, 4, 1),
        phone: '01000000000',
        intervalTime: Intervals.month,
        price: 200,
        note: 'line one\nline two',
        createdAt: DateTime(2026, 4, 1),
        updatedAt: DateTime(2026, 4, 1),
        version: 0,
      );

      final csvText = UserToCsvRow.toCSVFile([user]);
      final file = await writeCsv(csvText);
      final imported = await UsersFromCSV.readUsers(file);

      expect(imported['u-newline']!.note, 'line one\nline two');
    });

    test('round-trips double quotes in note', () async {
      final user = UserModel(
        id: 'u-quote',
        name: 'Omar',
        startDate: DateTime(2026, 4, 1),
        phone: '01000000000',
        intervalTime: Intervals.month,
        price: 200,
        note: 'Prefers "morning" slot',
        createdAt: DateTime(2026, 4, 1),
        updatedAt: DateTime(2026, 4, 1),
        version: 0,
      );

      final csvText = UserToCsvRow.toCSVFile([user]);
      final file = await writeCsv(csvText);
      final imported = await UsersFromCSV.readUsers(file);

      expect(imported['u-quote']!.note, 'Prefers "morning" slot');
    });

    test('header-only CSV returns empty map', () async {
      final csvText = UserToCsvRow.toCSVFile([]);
      final file = await writeCsv(csvText);

      final imported = await UsersFromCSV.readUsers(file);
      expect(imported, isEmpty);
    });

    test('malformed numeric price throws FieldException', () async {
      final file = await writeCsv(
        'id, name, imageName, imageUrl, startDate, endDate, phone, intervalTime, price, note, createdAt, updatedAt, isImageUploaded, isUserUploaded, imagePublicId, version\n'
        'u-bad, Ali, , , 2026-04-01, 2026-05-01, 010, 1, not_a_number, ok, 2026-04-01, 2026-04-01, false, false, , 0\n',
      );

      await expectLater(
        UsersFromCSV.readUsers(file),
        throwsA(isA<FieldException>()),
      );
    });
  });
}
