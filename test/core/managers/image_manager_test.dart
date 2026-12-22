import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:path/path.dart' as p;
import 'package:weider/core/apis_helper/errors/app_error_model.dart';
import 'package:weider/core/apis_helper/errors/enums/app_error_code.dart';
import 'package:weider/core/apis_helper/errors/enums/error_source.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/managers/image_manager.dart';
import 'package:weider/core/services/image_picker_service.dart';
import 'package:weider/core/utils/timezone_helper.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';
import 'package:weider/features/user/domain/services/notifications/notification_request.dart';
import 'package:weider/features/user/domain/services/notifications/notification_service.dart';
import 'package:weider/features/user/domain/usecases/store_user_use_case.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';

class _StubRepo implements UserRepoInterface {
  final Map<String, UserModel> store = {};
  bool failStore = false;
  bool failRemove = false;

  @override
  Future<Either<AppErrorModel, List<UserModel>>> getUsers() async =>
      right(store.values.toList());

  @override
  Future<Either<AppErrorModel, Unit>> storeUser({
    required UserModel newUser,
  }) async {
    if (failStore) {
      return left(
        AppErrorModel(
          code: AppErrorCode.storage,
          source: ErrorSource.storage,
          message: 'store failed',
        ),
      );
    }
    store[newUser.id] = newUser;
    return right(unit);
  }

  @override
  Future<Either<AppErrorModel, Unit>> removeUser({
    required String userId,
  }) async {
    if (failRemove) {
      return left(
        AppErrorModel(
          code: AppErrorCode.storage,
          source: ErrorSource.storage,
          message: 'remove failed',
        ),
      );
    }
    store.remove(userId);
    return right(unit);
  }
}

class _NoopNotifications implements NotificationService {
  @override
  Future<void> init() async {}
  @override
  Future<void> requestPermission() async {}
  @override
  Future<void> showNow({required NotificationRequest request}) async {}
  @override
  Future<void> schedule({required NotificationRequest request}) async {}
  @override
  Future<void> cancel({required int notificationId}) async {}
  @override
  Future<void> cancelAll() async {}
}

void main() {
  setUpAll(() {
    configureLocalTimeZone();
  });

  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('weider_img_test_');
    ImageManager.initWithDirectory(tempDir);
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  File createImage(String name) {
    final file = File(p.join(tempDir.path, name));
    file.writeAsBytesSync([1, 2, 3, 4]);
    return file;
  }

  UserModel makeUser(String id, {String? imageName}) {
    return UserModel(
      id: id,
      name: 'User $id',
      imageName: imageName,
      startDate: DateTime.now(),
      phone: '01552483586',
      intervalTime: Intervals.month,
      price: 250,
      version: 0,
    );
  }

  group('ImagePickerService compression config', () {
    test('defines bounded dimensions and quality for lightweight storage', () {
      expect(ImagePickerService.maxImageWidth, 800);
      expect(ImagePickerService.maxImageHeight, 800);
      expect(ImagePickerService.imageQuality, 75);
    });
  });

  group('ImageManager.cleanupOrphanedImages', () {
    test('keeps active images and removes unreferenced files', () async {
      final keep1 = createImage('active_1.jpg');
      final keep2 = createImage('active_2.png');
      final orphan1 = createImage('orphan_1.jpg');
      final orphan2 = createImage('orphan_2.jpg');
      final nestedDir = Directory(p.join(tempDir.path, 'nested'))..createSync();

      final deleted = await ImageManager.cleanupOrphanedImages({
        'active_1.jpg',
        'active_2.png',
      });

      expect(deleted, 2);
      expect(keep1.existsSync(), isTrue);
      expect(keep2.existsSync(), isTrue);
      expect(orphan1.existsSync(), isFalse);
      expect(orphan2.existsSync(), isFalse);
      expect(nestedDir.existsSync(), isTrue);
    });

    test('returns 0 gracefully when directory does not exist', () async {
      final missingDir = Directory(p.join(tempDir.path, 'missing'));
      final deleted = await ImageManager.cleanupOrphanedImages({
        'a.jpg',
      }, directory: missingDir);
      expect(deleted, 0);
    });

    test('delete removes existing image and ignores missing files', () async {
      final img = createImage('remove_me.jpg');
      await ImageManager.delete('remove_me.jpg');
      expect(img.existsSync(), isFalse);

      await ImageManager.delete('does_not_exist.jpg');
      await ImageManager.delete('');
    });
  });

  group('UserCubit image lifecycle cleanup', () {
    late _StubRepo repo;
    late UserCubit cubit;

    setUp(() {
      repo = _StubRepo();
      cubit = UserCubit(
        repo: repo,
        storeUserUseCase: StoreUserUseCase(
          repo: repo,
          notificationService: _NoopNotifications(),
          getReminderTime: () async => (hour: 9, minute: 0),
          getDailySummaryEnabled: () async => false,
        ),
      );
    });

    tearDown(() async {
      await cubit.close();
    });

    test('deletes user image when removeUser succeeds', () async {
      final img = createImage('user1.jpg');
      final user = makeUser('u1', imageName: 'user1.jpg');
      await cubit.putUser(newUser: user);

      await cubit.removeUser(id: 'u1');
      await Future<void>.delayed(Duration.zero);

      expect(img.existsSync(), isFalse);
    });

    test('does not delete user image if removeUser fails', () async {
      final img = createImage('user1.jpg');
      final user = makeUser('u1', imageName: 'user1.jpg');
      await cubit.putUser(newUser: user);

      repo.failRemove = true;
      await cubit.removeUser(id: 'u1');
      await Future<void>.delayed(Duration.zero);

      expect(img.existsSync(), isTrue);
    });

    test(
      'deletes previous image when photo is replaced and putUser succeeds',
      () async {
        final oldImg = createImage('old.jpg');
        final newImg = createImage('new.jpg');
        final user = makeUser('u1', imageName: 'old.jpg');
        await cubit.putUser(newUser: user);

        await cubit.putUser(newUser: user.copyWith(imageName: 'new.jpg'));
        await Future<void>.delayed(Duration.zero);

        expect(oldImg.existsSync(), isFalse);
        expect(newImg.existsSync(), isTrue);
      },
    );

    test(
      'keeps existing image when imageName is unchanged or putUser fails',
      () async {
        final img = createImage('same.jpg');
        final newImg = createImage('replacement.jpg');
        final user = makeUser('u1', imageName: 'same.jpg');
        await cubit.putUser(newUser: user);

        // Unchanged image
        await cubit.putUser(newUser: user.copyWith(name: 'Renamed'));
        await Future<void>.delayed(Duration.zero);
        expect(img.existsSync(), isTrue);

        // Failed update with new image
        repo.failStore = true;
        await cubit.putUser(
          newUser: user.copyWith(imageName: 'replacement.jpg'),
        );
        await Future<void>.delayed(Duration.zero);
        expect(img.existsSync(), isTrue);
        expect(newImg.existsSync(), isTrue);
      },
    );

    test('getAllUsers cleans orphaned images once per cubit launch', () async {
      final activeImg = createImage('active.jpg');
      final orphanImg = createImage('orphan.jpg');
      repo.store['u1'] = makeUser('u1', imageName: 'active.jpg');

      await cubit.getAllUsers();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(activeImg.existsSync(), isTrue);
      expect(orphanImg.existsSync(), isFalse);

      // Second getAllUsers does not repeat orphan sweep
      final tempFile = createImage('created_later.jpg');
      await cubit.getAllUsers();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(tempFile.existsSync(), isTrue);
    });
  });
}
