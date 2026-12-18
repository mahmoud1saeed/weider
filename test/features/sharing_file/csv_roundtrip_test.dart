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

  group('CSV export/import baseline', () {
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
  });

  group('Current CSV edge-case limitations (pre-Phase 2B fix)', () {
    test('empty CSV currently throws StateError on rows.first', () async {
      final file = await writeCsv('');

      await expectLater(
        UsersFromCSV.readUsers(file),
        throwsA(isA<StateError>()),
      );
    });

    test('null phone and note currently serialize as literal "null"', () async {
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
      final file = await writeCsv(csvText);
      final imported = await UsersFromCSV.readUsers(file);

      // Characterizes current raw string interpolation bug:
      expect(imported['u-null']!.phone, 'null');
      expect(imported['u-null']!.note, 'null');
    });

    test('unquoted comma in note shifts columns and fails parsing', () async {
      final user = UserModel(
        id: 'u-comma',
        name: 'Tariq',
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

      // Characterizes current bug: unescaped comma shifts `createdAt` to the
      // second half of `note`, causing FormatException during date parsing.
      await expectLater(
        UsersFromCSV.readUsers(file),
        throwsA(isA<FormatException>()),
      );
    });

    test('unquoted newline in note splits row and fails parsing', () async {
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

      await expectLater(
        UsersFromCSV.readUsers(file),
        throwsA(isA<FormatException>()),
      );
    });

    test(
      'quotes inside note without CSV escaping cause parse failure',
      () async {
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

        // Quote mid-field in raw CSV is preserved literally when valid or breaks
        // if unclosed; verify current round-trip or AppException behavior.
        final imported = await UsersFromCSV.readUsers(file);
        expect(imported['u-quote']!.note, 'Prefers "morning" slot');
      },
    );

    test('header-only CSV throws no users and returns empty map', () async {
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
