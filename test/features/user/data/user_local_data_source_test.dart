import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:weider/core/constants/adapter_keys.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/features/user/data/data_sources/user_local_data_source.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

/// Simulates a legacy v0 Hive adapter (16 fields, without indices 17 & 18).
class _LegacyUserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = AdapterKeys.userModel;

  @override
  UserModel read(BinaryReader reader) => throw UnimplementedError();

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.imagePath)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.startDate)
      ..writeByte(5)
      ..write(obj.phone)
      ..writeByte(6)
      ..write(obj.intervalTime)
      ..writeByte(7)
      ..write(obj.price)
      ..writeByte(8)
      ..write(obj.note)
      ..writeByte(9)
      ..write(obj.subscriptions)
      ..writeByte(10)
      ..write(obj.imageName)
      ..writeByte(11)
      ..write(obj.updatedAt)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.isImageUploaded)
      ..writeByte(14)
      ..write(obj.isUserUploaded)
      ..writeByte(15)
      ..write(obj.imagePublicId)
      ..writeByte(16)
      ..write(obj.version);
  }
}

/// Minimal in-memory [BinaryWriter] / [BinaryReader] pair to replay a legacy
/// 16-field Hive payload through [UserModelAdapter.read].
class _FakeBinaryWriter implements BinaryWriter {
  final List<int> bytes = [];
  final List<dynamic> values = [];

  @override
  void writeByte(int byte) => bytes.add(byte);

  @override
  void write<T>(T value, {bool writeTypeId = true}) => values.add(value);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBinaryReader implements BinaryReader {
  final List<int> _bytes;
  final List<dynamic> _values;
  var _byteIdx = 0;
  var _valIdx = 0;

  _FakeBinaryReader(this._bytes, this._values);

  @override
  int readByte() => _bytes[_byteIdx++];

  @override
  dynamic read([int? typeId]) => _values[_valIdx++];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory tempDir;
  late Box<UserModel> box;
  late UserLocalDataSource dataSource;

  UserModel makeUser({
    required String id,
    required String name,
    DateTime? updatedAt,
    bool isDeleted = false,
    DateTime? deletedAt,
  }) {
    return UserModel(
      id: id,
      name: name,
      startDate: DateTime(2026, 1, 1),
      phone: '01552483586',
      intervalTime: Intervals.month,
      price: 300,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: updatedAt,
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      version: 0,
    );
  }

  setUpAll(() {
    if (!Hive.isAdapterRegistered(AdapterKeys.intervals)) {
      Hive.registerAdapter<Intervals>(IntervalsAdapter());
    }
    if (!Hive.isAdapterRegistered(AdapterKeys.userModel)) {
      Hive.registerAdapter<UserModel>(UserModelAdapter());
    }
    if (!Hive.isAdapterRegistered(AdapterKeys.subscription)) {
      Hive.registerAdapter<SubscriptionModel>(SubscriptionModelAdapter());
    }
  });

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('weider_hive_soft_del_');
    Hive.init(tempDir.path);
    box = await Hive.openBox<UserModel>('users_test');
    dataSource = UserLocalDataSource(box: box);
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('UserLocalDataSource soft delete & sync support', () {
    test(
      'removeOneUser soft-deletes in Hive and hides from UI queries',
      () async {
        final user = makeUser(id: 'u-1', name: 'Ahmed');
        await dataSource.storeUser(user: user);

        final removeRes = await dataSource.removeOneUser('u-1');
        expect(removeRes.isRight(), isTrue);

        final rawStored = box.get('u-1');
        expect(rawStored, isNotNull);
        expect(rawStored!.isDeleted, isTrue);
        expect(rawStored.deletedAt, isNotNull);
        expect(rawStored.deletedAt!.isUtc, isTrue);
        expect(rawStored.updatedAt, isNotNull);
        expect(rawStored.updatedAt!.isUtc, isTrue);

        final uiUsers = (await dataSource.getAllUsers())
            .getRight()
            .toNullable()!;
        expect(uiUsers, isEmpty);

        final filtered = (await dataSource.getFilteredUsers(
          userName: 'Ahmed',
        )).getRight().toNullable()!;
        expect(filtered, isEmpty);

        final single = (await dataSource.getOneUser(
          'u-1',
        )).getRight().toNullable();
        expect(single, isNull);

        final syncUsers = (await dataSource.getAllUsersIncludingDeleted())
            .getRight()
            .toNullable()!;
        expect(syncUsers.length, 1);
        expect(syncUsers.first.isDeleted, isTrue);
      },
    );

    test(
      'storeUser stamps UTC updatedAt by default and preserves remote timestamp when flagged',
      () async {
        final oldRemoteTime = DateTime.utc(2025, 1, 1, 10, 0);
        final user = makeUser(
          id: 'u-ts',
          name: 'Initial',
          updatedAt: oldRemoteTime,
        );

        // Default local store stamps current UTC time
        await dataSource.storeUser(user: user);
        final savedLocal = box.get('u-ts')!;
        expect(savedLocal.updatedAt, isNotNull);
        expect(savedLocal.updatedAt!.isUtc, isTrue);
        expect(savedLocal.updatedAt!.isAfter(oldRemoteTime), isTrue);

        // Remote store with older timestamp does NOT overwrite newer local record
        final olderRemote = user.copyWith(
          name: 'Stale Remote',
          updatedAt: oldRemoteTime,
        );
        await dataSource.storeUser(user: olderRemote, preserveUpdatedAt: true);
        expect(box.get('u-ts')!.name, 'Initial');

        // Remote store with newer timestamp DOES overwrite and preserves remote timestamp
        final newerRemoteTime = DateTime.now().toUtc().add(
          const Duration(minutes: 5),
        );
        final newerRemote = user.copyWith(
          name: 'Fresh Remote',
          updatedAt: newerRemoteTime,
        );
        await dataSource.storeUser(user: newerRemote, preserveUpdatedAt: true);
        expect(box.get('u-ts')!.name, 'Fresh Remote');
        expect(box.get('u-ts')!.updatedAt, newerRemoteTime);
      },
    );

    test(
      'UserModelAdapter reads legacy 16-field Hive records with isDeleted=false and deletedAt=null',
      () async {
        final legacyUser = makeUser(id: 'u-legacy', name: 'Legacy Member');

        final writer = _FakeBinaryWriter();
        _LegacyUserModelAdapter().write(writer, legacyUser);

        final reader = _FakeBinaryReader(writer.bytes, writer.values);
        final decoded = UserModelAdapter().read(reader);

        expect(decoded.id, 'u-legacy');
        expect(decoded.name, 'Legacy Member');
        expect(decoded.isDeleted, isFalse);
        expect(decoded.deletedAt, isNull);
      },
    );
  });
}
