import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:weider/core/constants/adapter_keys.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/features/sync/data/sync_coordinator.dart';
import 'package:weider/features/sync/domain/repositories/nearby_transport.dart';
import 'package:weider/features/sync/presentation/controllers/sync_cubit/sync_cubit.dart';
import 'package:weider/features/user/data/data_sources/user_local_data_source.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

class _FakeNearbyTransport implements NearbyTransport {
  final String localEndpointId;
  final Directory peerCacheDir;
  final bool deliverMetaAfterFile;
  final bool deliverImagesDoneEarly;

  final _controller = StreamController<NearbySyncEvent>.broadcast();
  _FakeNearbyTransport? peer;
  int _nextPayloadId = 1;
  bool stopAllCalled = false;

  _FakeNearbyTransport({
    required this.localEndpointId,
    required this.peerCacheDir,
    this.deliverMetaAfterFile = false,
    this.deliverImagesDoneEarly = false,
  });

  static void link(_FakeNearbyTransport a, _FakeNearbyTransport b) {
    a.peer = b;
    b.peer = a;
  }

  @override
  bool get isSupported => true;

  @override
  Stream<NearbySyncEvent> get events => _controller.stream;

  void emitEvent(NearbySyncEvent event) {
    if (!_controller.isClosed) {
      _controller.add(event);
    }
  }

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<void> startAdvertising(String deviceName) async {}

  @override
  Future<void> startDiscovery() async {}

  @override
  Future<void> stopAll() async {
    stopAllCalled = true;
  }

  @override
  Future<void> connectToEndpoint({
    required String endpointId,
    required String deviceName,
  }) async {}

  @override
  Future<void> acceptConnection(String endpointId) async {}

  @override
  Future<void> rejectConnection(String endpointId) async {}

  @override
  Future<String> sendBytes({
    required String endpointId,
    required Uint8List bytes,
  }) async {
    final payloadId = 'b_${_nextPayloadId++}';
    final target = peer!;
    final delay = deliverMetaAfterFile
        ? const Duration(milliseconds: 25)
        : Duration.zero;
    unawaited(
      Future<void>.delayed(delay, () {
        target.emitEvent(
          BytesReceivedEvent(
            endpointId: localEndpointId,
            payloadId: payloadId,
            bytes: Uint8List.fromList(bytes),
          ),
        );
      }),
    );
    return payloadId;
  }

  @override
  Future<String> sendFile({
    required String endpointId,
    required String filePath,
  }) async {
    final payloadId = 'f_${_nextPayloadId++}';
    final target = peer!;
    final copied = File(
      p.join(target.peerCacheDir.path, 'recv_${localEndpointId}_$payloadId'),
    );
    await File(filePath).copy(copied.path);

    final delay = deliverImagesDoneEarly
        ? const Duration(milliseconds: 40)
        : const Duration(milliseconds: 2);
    unawaited(
      Future<void>.delayed(delay, () {
        target.emitEvent(
          FileReceivedEvent(
            endpointId: localEndpointId,
            payloadId: payloadId,
            filePath: copied.path,
          ),
        );
      }),
    );
    return payloadId;
  }

  @override
  Future<void> dispose() async {
    await _controller.close();
  }
}

UserModel _user({
  required String id,
  required String name,
  required DateTime updatedAt,
  String? imageName,
  bool isDeleted = false,
  DateTime? deletedAt,
  double price = 300,
}) {
  return UserModel(
    id: id,
    name: name,
    startDate: DateTime.utc(2026, 1, 1),
    phone: '01552483586',
    intervalTime: Intervals.month,
    price: price,
    imageName: imageName,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: updatedAt,
    isDeleted: isDeleted,
    deletedAt: deletedAt,
    version: 0,
  );
}

void main() {
  late Directory rootTemp;
  late Box<UserModel> boxA;
  late Box<UserModel> boxB;
  late UserLocalDataSource dsA;
  late UserLocalDataSource dsB;
  late Directory imgDirA;
  late Directory imgDirB;
  late Directory cacheDirA;
  late Directory cacheDirB;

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
    rootTemp = Directory.systemTemp.createTempSync('weider_sync_coord_');
    final hiveDir = Directory(p.join(rootTemp.path, 'hive'))..createSync();
    imgDirA = Directory(p.join(rootTemp.path, 'img_a'))..createSync();
    imgDirB = Directory(p.join(rootTemp.path, 'img_b'))..createSync();
    cacheDirA = Directory(p.join(rootTemp.path, 'cache_a'))..createSync();
    cacheDirB = Directory(p.join(rootTemp.path, 'cache_b'))..createSync();

    Hive.init(hiveDir.path);
    boxA = await Hive.openBox<UserModel>('box_a');
    boxB = await Hive.openBox<UserModel>('box_b');
    dsA = UserLocalDataSource(box: boxA);
    dsB = UserLocalDataSource(box: boxB);
  });

  tearDown(() async {
    await Hive.close();
    if (rootTemp.existsSync()) {
      rootTemp.deleteSync(recursive: true);
    }
  });

  SyncCoordinator buildCoordinator(
    _FakeNearbyTransport transport,
    UserLocalDataSource ds,
    Directory imgDir,
    String deviceId,
  ) {
    return SyncCoordinator(
      transport: transport,
      userLocalDataSource: ds,
      deviceIdProvider: () => deviceId,
      imageExists: (name) async => File(p.join(imgDir.path, name)).exists(),
      getImageFile: (name) async => File(p.join(imgDir.path, name)),
      saveReceivedImage: (sourcePath, name) async {
        final dest = File(p.join(imgDir.path, name));
        await File(sourcePath).copy(dest.path);
      },
      ackGraceDuration: const Duration(milliseconds: 50),
    );
  }

  group('SyncCoordinator end-to-end two-way sync', () {
    test(
      'merges members, propagates soft-delete and revival, and transfers only missing images',
      () async {
        final transportA = _FakeNearbyTransport(
          localEndpointId: 'ep-a',
          peerCacheDir: cacheDirA,
        );
        final transportB = _FakeNearbyTransport(
          localEndpointId: 'ep-b',
          peerCacheDir: cacheDirB,
        );
        _FakeNearbyTransport.link(transportA, transportB);
        addTearDown(() async {
          await transportA.dispose();
          await transportB.dispose();
        });

        // Prepare images on Device A and Device B
        await File(
          p.join(imgDirA.path, 'photo_a.jpg'),
        ).writeAsBytes([10, 20, 30]);
        await File(p.join(imgDirA.path, 'shared.jpg')).writeAsBytes([1, 2, 3]);
        await File(
          p.join(imgDirB.path, 'photo_b.jpg'),
        ).writeAsBytes([40, 50, 60]);
        await File(
          p.join(imgDirB.path, 'revive.jpg'),
        ).writeAsBytes([70, 80, 90]);
        await File(p.join(imgDirB.path, 'shared.jpg')).writeAsBytes([1, 2, 3]);

        // Seed Device A
        await dsA.storeUsers(
          preserveUpdatedAt: true,
          users: [
            _user(
              id: 'u-a',
              name: 'From A',
              imageName: 'photo_a.jpg',
              updatedAt: DateTime.utc(2026, 7, 1, 10),
            ),
            _user(
              id: 'u-del',
              name: 'Deleted on A',
              isDeleted: true,
              deletedAt: DateTime.utc(2026, 7, 1, 20),
              updatedAt: DateTime.utc(2026, 7, 1, 20),
            ),
            _user(
              id: 'u-revive',
              name: 'Deleted Earlier',
              isDeleted: true,
              deletedAt: DateTime.utc(2026, 7, 1, 10),
              updatedAt: DateTime.utc(2026, 7, 1, 10),
            ),
            _user(
              id: 'u-shared',
              name: 'Shared Updated on A',
              imageName: 'shared.jpg',
              updatedAt: DateTime.utc(2026, 7, 1, 15),
            ),
          ],
        );

        // Seed Device B
        await dsB.storeUsers(
          preserveUpdatedAt: true,
          users: [
            _user(
              id: 'u-b',
              name: 'From B',
              imageName: 'photo_b.jpg',
              updatedAt: DateTime.utc(2026, 7, 1, 10),
            ),
            _user(
              id: 'u-del',
              name: 'Still Active on B',
              updatedAt: DateTime.utc(2026, 7, 1, 10),
            ),
            _user(
              id: 'u-revive',
              name: 'Revived on B',
              imageName: 'revive.jpg',
              isDeleted: false,
              updatedAt: DateTime.utc(2026, 7, 1, 22),
            ),
            _user(
              id: 'u-shared',
              name: 'Shared Older on B',
              imageName: 'shared.jpg',
              updatedAt: DateTime.utc(2026, 7, 1, 12),
            ),
          ],
        );

        final coordA = buildCoordinator(transportA, dsA, imgDirA, 'dev-a');
        final coordB = buildCoordinator(transportB, dsB, imgDirB, 'dev-b');

        final results = await Future.wait([
          coordA.runSync(endpointId: 'ep-b', deviceName: 'Phone A'),
          coordB.runSync(endpointId: 'ep-a', deviceName: 'Phone B'),
        ]);

        final summaryA = results[0];
        final summaryB = results[1];

        expect(summaryA.added, 1); // u-b
        expect(summaryA.updated, 1); // u-revive
        expect(summaryA.deleted, 0);
        expect(summaryA.imagesSynced, 2); // photo_b.jpg, revive.jpg

        expect(summaryB.added, 1); // u-a
        expect(summaryB.updated, 1); // u-shared
        expect(summaryB.deleted, 1); // u-del
        expect(
          summaryB.imagesSynced,
          1,
        ); // photo_a.jpg only (shared.jpg existed)

        // Both devices hide u-del from UI and have u-a, u-b, u-revive, u-shared active
        final uiA = (await dsA.getAllUsers()).getRight().toNullable()!;
        final uiB = (await dsB.getAllUsers()).getRight().toNullable()!;
        expect(uiA.map((u) => u.id).toSet(), {
          'u-a',
          'u-b',
          'u-revive',
          'u-shared',
        });
        expect(uiB.map((u) => u.id).toSet(), {
          'u-a',
          'u-b',
          'u-revive',
          'u-shared',
        });

        final allB = (await dsB.getAllUsersIncludingDeleted())
            .getRight()
            .toNullable()!;
        expect(allB.firstWhere((u) => u.id == 'u-del').isDeleted, isTrue);

        // Verify transferred image contents
        expect(await File(p.join(imgDirB.path, 'photo_a.jpg')).readAsBytes(), [
          10,
          20,
          30,
        ]);
        expect(await File(p.join(imgDirA.path, 'photo_b.jpg')).readAsBytes(), [
          40,
          50,
          60,
        ]);
        expect(await File(p.join(imgDirA.path, 'revive.jpg')).readAsBytes(), [
          70,
          80,
          90,
        ]);
      },
    );

    test(
      'handles out-of-order file/meta delivery and missing sender image files safely',
      () async {
        final transportA = _FakeNearbyTransport(
          localEndpointId: 'ep-a',
          peerCacheDir: cacheDirA,
          deliverMetaAfterFile: true,
          deliverImagesDoneEarly: true,
        );
        final transportB = _FakeNearbyTransport(
          localEndpointId: 'ep-b',
          peerCacheDir: cacheDirB,
          deliverMetaAfterFile: true,
          deliverImagesDoneEarly: true,
        );
        _FakeNearbyTransport.link(transportA, transportB);
        addTearDown(() async {
          await transportA.dispose();
          await transportB.dispose();
        });

        await File(p.join(imgDirA.path, 'real.jpg')).writeAsBytes([7, 8, 9]);
        await dsA.storeUsers(
          preserveUpdatedAt: true,
          users: [
            _user(
              id: 'u-real',
              name: 'Has Real Photo',
              imageName: 'real.jpg',
              updatedAt: DateTime.utc(2026, 7, 2, 10),
            ),
            _user(
              id: 'u-ghost',
              name: 'Missing File On Disk',
              imageName: 'ghost.jpg',
              updatedAt: DateTime.utc(2026, 7, 2, 10),
            ),
          ],
        );

        final coordA = buildCoordinator(transportA, dsA, imgDirA, 'dev-a');
        final coordB = buildCoordinator(transportB, dsB, imgDirB, 'dev-b');

        final results = await Future.wait([
          coordA.runSync(endpointId: 'ep-b', deviceName: 'Phone A'),
          coordB.runSync(endpointId: 'ep-a', deviceName: 'Phone B'),
        ]);

        expect(results[1].added, 2);
        expect(results[1].imagesSynced, 1);
        expect(await File(p.join(imgDirB.path, 'real.jpg')).readAsBytes(), [
          7,
          8,
          9,
        ]);
        expect(await File(p.join(imgDirB.path, 'ghost.jpg')).exists(), isFalse);
      },
    );
  });

  group('SyncCubit lifecycle', () {
    test(
      'transitions through discovery, PIN confirmation, sync, and completion',
      () async {
        final transportA = _FakeNearbyTransport(
          localEndpointId: 'ep-a',
          peerCacheDir: cacheDirA,
        );
        final transportB = _FakeNearbyTransport(
          localEndpointId: 'ep-b',
          peerCacheDir: cacheDirB,
        );
        _FakeNearbyTransport.link(transportA, transportB);
        addTearDown(() async {
          await transportA.dispose();
          await transportB.dispose();
        });

        await dsB.storeUsers(
          preserveUpdatedAt: true,
          users: [
            _user(
              id: 'u-remote',
              name: 'Remote Member',
              updatedAt: DateTime.utc(2026, 7, 3, 12),
            ),
          ],
        );

        final coordA = buildCoordinator(transportA, dsA, imgDirA, 'dev-a');
        final coordB = buildCoordinator(transportB, dsB, imgDirB, 'dev-b');
        final cubitA = SyncCubit(
          transport: transportA,
          coordinator: coordA,
          deviceName: 'Phone A',
        );
        addTearDown(cubitA.close);

        await cubitA.startDiscovery();
        expect(cubitA.state.phase, SyncPhase.discovering);

        transportA.emitEvent(
          const EndpointFoundEvent(endpointId: 'ep-b', endpointName: 'Phone B'),
        );
        await Future<void>.delayed(Duration.zero);
        expect(cubitA.state.discoveredEndpoints.length, 1);

        await cubitA.connectToEndpoint(cubitA.state.discoveredEndpoints.first);
        expect(cubitA.state.phase, SyncPhase.connecting);

        transportA.emitEvent(
          const ConnectionInitiatedEvent(
            endpointId: 'ep-b',
            endpointName: 'Phone B',
            authenticationDigits: '4821',
            isIncoming: false,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(cubitA.state.phase, SyncPhase.awaitingPinConfirmation);
        expect(cubitA.state.pendingConnection?.authenticationDigits, '4821');

        await cubitA.acceptPin();
        expect(cubitA.state.phase, SyncPhase.connecting);

        final syncBFuture = coordB.runSync(
          endpointId: 'ep-a',
          deviceName: 'Phone B',
        );
        transportA.emitEvent(
          const ConnectionResultEvent(endpointId: 'ep-b', isSuccess: true),
        );

        await syncBFuture;
        await Future<void>.delayed(const Duration(milliseconds: 80));

        expect(cubitA.state.phase, SyncPhase.completed);
        expect(cubitA.state.summary?.added, 1);
        expect(transportA.stopAllCalled, isTrue);
      },
    );
  });
}
