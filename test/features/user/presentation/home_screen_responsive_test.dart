import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weider/core/dependency_injection/di.dart';
import 'package:weider/core/utils/locale_cubit.dart';
import 'package:weider/features/app_update/presentation/controllers/update_cubit.dart';
import 'package:weider/features/cloud_backup/data/services/auto_backup_scheduler.dart';
import 'package:weider/features/notifications/presentation/controllers/notification_center_cubit.dart';
import 'package:weider/features/sharing_file/presentation/controllers/export_file/export_file_cubit.dart';
import 'package:weider/features/sharing_file/presentation/controllers/import_file/import_file_cubit.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/view/home_screen.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/home_tablet_master_detail.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/user_card_list.dart';
import 'package:weider/features/user/presentation/widgets/payment/payment_status_badge.dart';
import 'package:weider/l10n/app_localizations.dart';

import 'helpers/home_screen_fakes.dart';

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _expectNoMonetaryStringsVisible(WidgetTester tester) {
  final l10n = lookupAppLocalizations(const Locale('ar'));
  final forbidden = <String>[
    l10n.monthlyRevenue,
    l10n.pendingReceivables,
    l10n.totalCollected,
    l10n.advanceCredit,
    l10n.price,
    '450',
    '999',
    'EGP',
    'ج.م',
    r'$',
  ];
  for (final token in forbidden) {
    expect(
      find.textContaining(token, skipOffstage: false),
      findsNothing,
      reason: 'Unexpected monetary text "$token" visible on HomeScreen.',
    );
  }
  expect(
    find.descendant(
      of: find.byType(PaymentStatusBadge),
      matching: find.byType(Text),
      skipOffstage: false,
    ),
    findsNothing,
  );
}

Widget _buildHomeHarness({
  required LocaleCubit localeCubit,
  required UserCubit userCubit,
  required ImportFileCubit importFileCubit,
  required NotificationCenterCubit notificationCenterCubit,
}) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<LocaleCubit>.value(value: localeCubit),
      BlocProvider<UserCubit>.value(value: userCubit),
      BlocProvider<ImportFileCubit>.value(value: importFileCubit),
      BlocProvider<NotificationCenterCubit>.value(
        value: notificationCenterCubit,
      ),
    ],
    child: MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
    ),
  );
}

void main() {
  late LocaleCubit localeCubit;
  late UserCubit userCubit;
  late ImportFileCubit importFileCubit;
  late NotificationCenterCubit notificationCenterCubit;

  setUp(() async {
    await sl.reset();
    sl.registerFactory<UpdateCubit>(FakeUpdateCubit.new);
    sl.registerFactory<ExportFileCubit>(FakeExportFileCubit.new);
    sl.registerLazySingleton<AutoBackupScheduler>(FakeAutoBackupScheduler.new);

    localeCubit = LocaleCubit();
    userCubit = createFakeUserCubit(sampleHomeUsers());
    importFileCubit = FakeImportFileCubit();
    notificationCenterCubit = FakeNotificationCenterCubit();
  });

  tearDown(() async {
    await notificationCenterCubit.close();
    await importFileCubit.close();
    await userCubit.close();
    await localeCubit.close();
    await sl.reset();
  });

  Future<void> scrollToUserCardList(WidgetTester tester) async {
    final sliverFinder = find.descendant(
      of: find.byType(UserCardList),
      matching: find.byWidgetPredicate(
        (widget) => widget is SliverList || widget is SliverGrid,
      ),
    );
    if (sliverFinder.evaluate().isNotEmpty) return;
    final scrollable = find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(sliverFinder, 200, scrollable: scrollable);
    await tester.pumpAndSettle();
  }

  Future<void> pumpHomeAt(WidgetTester tester, Size size) async {
    _setViewport(tester, size);
    await tester.pumpWidget(
      _buildHomeHarness(
        localeCubit: localeCubit,
        userCubit: userCubit,
        importFileCubit: importFileCubit,
        notificationCenterCubit: notificationCenterCubit,
      ),
    );
    await tester.pumpAndSettle();
    await scrollToUserCardList(tester);
  }

  group('HomeScreen responsive layouts', () {
    testWidgets('390px renders mobile SliverList without rail or money text', (
      tester,
    ) async {
      await pumpHomeAt(tester, const Size(390, 844));

      expect(find.byType(NavigationRail), findsNothing);
      expect(
        find.descendant(
          of: find.byType(UserCardList),
          matching: find.byType(SliverList),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(UserCardList),
          matching: find.byType(SliverGrid),
        ),
        findsNothing,
      );
      _expectNoMonetaryStringsVisible(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '700px renders collapsed rail; inner width < 600 keeps SliverList',
      (tester) async {
        // 700 - rail (~80) - divider (1) - 5.sp*2 (70) = 549 < 600 breakpoint.
        await pumpHomeAt(tester, const Size(700, 900));

        final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
        expect(rail.extended, isFalse);
        expect(
          find.descendant(
            of: find.byType(UserCardList),
            matching: find.byType(SliverList),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(UserCardList),
            matching: find.byType(SliverGrid),
          ),
          findsNothing,
        );
        _expectNoMonetaryStringsVisible(tester);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '800px renders collapsed rail and 2-col SliverGrid without money text',
      (tester) async {
        // 800 - rail (~80) - divider (1) - 5.sp*2 (80) = 639 >= 600 breakpoint,
        // and 800 < 840 so HomeTabletMasterDetail is not active.
        await pumpHomeAt(tester, const Size(800, 900));

        final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
        expect(rail.extended, isFalse);
        final gridFinder = find.descendant(
          of: find.byType(UserCardList),
          matching: find.byType(SliverGrid),
        );
        expect(gridFinder, findsOneWidget);
        final grid = tester.widget<SliverGrid>(gridFinder);
        final delegate =
            grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
        expect(delegate.crossAxisCount, 2);
        expect(
          find.descendant(
            of: find.byType(UserCardList),
            matching: find.byType(SliverList),
          ),
          findsNothing,
        );
        _expectNoMonetaryStringsVisible(tester);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '1024px renders extended rail and master-detail SliverList without money text',
      (tester) async {
        await pumpHomeAt(tester, const Size(1024, 768));

        final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
        expect(rail.extended, isTrue);
        expect(find.byType(HomeTabletMasterDetail), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(UserCardList),
            matching: find.byType(SliverList),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(UserCardList),
            matching: find.byType(SliverGrid),
          ),
          findsNothing,
        );

        _expectNoMonetaryStringsVisible(tester);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
