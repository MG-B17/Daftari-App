import 'package:daftariapp/core/database/app_database.dart';
import 'package:daftariapp/core/services/date/date_service.dart';
import 'package:daftariapp/core/services/greeting/greeting_service.dart';
import 'package:daftariapp/core/services/ledger_name/ledger_name_service.dart';
import 'package:daftariapp/core/theme/app_theme.dart';
import 'package:daftariapp/core/utils/app_date_utils.dart';
import 'package:daftariapp/core/widgets/app_button.dart';
import 'package:daftariapp/features/auth/session/domain/entities/auth_user.dart';
import 'package:daftariapp/features/auth/session/domain/usecases/confirm_ledger_link_usecase.dart';
import 'package:daftariapp/features/auth/session/domain/usecases/sign_out_usecase.dart';
import 'package:daftariapp/features/auth/session/presentation/cubit/auth_session_cubit.dart';
import 'package:daftariapp/features/auth/widgets/account_settings_section.dart';
import 'package:daftariapp/features/dashboard/domain/entities/dashboard_summary_entity.dart';
import 'package:daftariapp/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:daftariapp/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:daftariapp/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:daftariapp/l10n/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../../features/auth/auth_test_fakes.dart';

class _ControllableDateService implements DateService {
  _ControllableDateService(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

class _SequenceDateService implements DateService {
  _SequenceDateService(this._timestamps);

  final List<DateTime> _timestamps;
  int calls = 0;

  @override
  DateTime now() {
    final index = calls < _timestamps.length ? calls : _timestamps.length - 1;
    calls++;
    return _timestamps[index];
  }
}

class _StaticDashboardCubit extends Cubit<DashboardState>
    implements DashboardCubit {
  _StaticDashboardCubit()
    : super(
        const DashboardState(
          loading: false,
          summary: DashboardSummaryEntity.empty(),
        ),
      );

  int refreshCalls = 0;

  @override
  Future<void> refresh() async => refreshCalls++;

  @override
  Future<void> refreshIfDayChanged() async {}
}

void main() {
  setUpAll(AppDateUtils.initialize);

  Widget wrapApp({
    required Widget child,
    Locale locale = const Locale('ar'),
    bool disableAnimations = false,
  }) => ScreenUtilInit(
    designSize: const Size(390, 844),
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (context, _) => MaterialApp(
      locale: locale,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: disableAnimations
          ? (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            )
          : null,
      home: Scaffold(body: child),
    ),
  );

  group('DashboardHeader greeting boundaries & locale', () {
    testWidgets(
      'foreground rollover updates caption across 05:00, 12:00, 18:00 and overnight without ledger refreshes',
      (tester) async {
        final clock = _ControllableDateService(DateTime(2026, 11, 30, 4, 59));
        final greetingService = GreetingService(clock);
        final dashboardCubit = _StaticDashboardCubit();
        addTearDown(dashboardCubit.close);

        await tester.pumpWidget(
          wrapApp(
            locale: const Locale('en'),
            child: BlocProvider<DashboardCubit>.value(
              value: dashboardCubit,
              child: DashboardScreen(greetingService: greetingService),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Good evening, boss,'), findsOneWidget);

        // Cross 05:00 -> Morning.
        clock.current = DateTime(2026, 11, 30, 5, 0);
        await tester.pump(const Duration(minutes: 1));
        expect(find.text('Good morning, boss,'), findsOneWidget);

        // Cross 12:00 -> Afternoon.
        clock.current = DateTime(2026, 11, 30, 12, 0);
        await tester.pump(const Duration(hours: 7));
        expect(find.text('Good afternoon, boss,'), findsOneWidget);

        // Cross 18:00 -> Evening.
        clock.current = DateTime(2026, 11, 30, 18, 0);
        await tester.pump(const Duration(hours: 6));
        expect(find.text('Good evening, boss,'), findsOneWidget);

        // Cross overnight to next morning 05:00 -> Morning.
        clock.current = DateTime(2026, 12, 1, 5, 0);
        await tester.pump(const Duration(hours: 11));
        expect(find.text('Good morning, boss,'), findsOneWidget);

        // Ledger subscription was never triggered by greeting rollover.
        expect(dashboardCubit.refreshCalls, 0);

        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets(
      'resume after crossing multiple boundaries updates immediately',
      (tester) async {
        final clock = _ControllableDateService(DateTime(2026, 11, 30, 8, 30));
        final greetingService = GreetingService(clock);

        await tester.pumpWidget(
          wrapApp(
            locale: const Locale('en'),
            child: DashboardHeader(greetingService: greetingService),
          ),
        );
        expect(find.text('Good morning, boss,'), findsOneWidget);

        // App goes to background, crosses 12:00 and 18:00, and resumes at 21:00.
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        clock.current = DateTime(2026, 11, 30, 21, 0);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();

        expect(find.text('Good evening, boss,'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets(
      'changing language immediately renders current period in selected language',
      (tester) async {
        final clock = _ControllableDateService(DateTime(2026, 11, 30, 14, 0));
        final greetingService = GreetingService(clock);
        final localeNotifier = ValueNotifier<Locale>(const Locale('ar'));
        addTearDown(localeNotifier.dispose);

        await tester.pumpWidget(
          ValueListenableBuilder<Locale>(
            valueListenable: localeNotifier,
            builder: (context, locale, _) => wrapApp(
              locale: locale,
              child: DashboardHeader(greetingService: greetingService),
            ),
          ),
        );
        expect(find.text('مساء الخير يا معلم،'), findsOneWidget);

        localeNotifier.value = const Locale('en');
        await tester.pump();
        expect(find.text('Good afternoon, boss,'), findsOneWidget);

        // Morning in Arabic vs English.
        clock.current = DateTime(2026, 11, 30, 9, 0);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
        expect(find.text('Good morning, boss,'), findsOneWidget);

        localeNotifier.value = const Locale('ar');
        await tester.pump();
        expect(find.text('صباح الخير يا معلم،'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets('disposal cancels boundary timer cleanly', (tester) async {
      final clock = _ControllableDateService(DateTime(2026, 11, 30, 11, 59));
      final greetingService = GreetingService(clock);

      await tester.pumpWidget(
        wrapApp(
          locale: const Locale('en'),
          child: DashboardHeader(greetingService: greetingService),
        ),
      );
      expect(find.text('Good morning, boss,'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      clock.current = DateTime(2026, 11, 30, 12, 0);
      await tester.pump(const Duration(minutes: 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'single clock read on mount schedules noon rollover instead of waiting until 18:00',
      (tester) async {
        final clock = _SequenceDateService([
          DateTime(2026, 11, 30, 11, 59, 59, 999),
          DateTime(2026, 11, 30, 12, 0, 0, 0),
        ]);
        final greetingService = GreetingService(clock);

        await tester.pumpWidget(
          wrapApp(
            locale: const Locale('en'),
            child: DashboardHeader(greetingService: greetingService),
          ),
        );
        expect(clock.calls, 1);
        expect(find.text('Good morning, boss,'), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 1));
        expect(clock.calls, 2);
        expect(find.text('Good afternoon, boss,'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
      },
    );
  });

  group('DashboardHeader conditional ledger name', () {
    testWidgets(
      'shows ledger name when signed in and omits second line & spacing for guest or missing name in Arabic and English',
      (tester) async {
        final clock = _ControllableDateService(DateTime(2026, 11, 30, 9, 0));
        final greetingService = GreetingService(clock);
        final db = AppDatabase(NativeDatabase.memory());
        final ledgerNameService = LedgerNameService(db.ledgerNameDao);
        addTearDown(() async {
          ledgerNameService.dispose();
          await db.close();
        });

        for (final locale in const [Locale('ar'), Locale('en')]) {
          await tester.pumpWidget(
            wrapApp(
              locale: locale,
              child: DashboardHeader(
                greetingService: greetingService,
                ledgerNameService: ledgerNameService,
              ),
            ),
          );

          // Guest / unresolved: only greeting line, no second line or extra height.
          expect(
            find.byKey(const ValueKey('dashboard-greeting')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('dashboard-ledger-name')),
            findsNothing,
          );
          final guestHeaderHeight = tester
              .getSize(find.byType(DashboardHeader))
              .height;
          final greetingHeight = tester
              .getSize(find.byKey(const ValueKey('dashboard-greeting')))
              .height;
          expect(guestHeaderHeight, closeTo(greetingHeight, 0.1));

          // Authenticated with shop name -> renders second line.
          await tester.runAsync(
            () => ledgerNameService.syncSession(
              status: LedgerNameSessionStatus.authenticated,
              accountId: 'user-a',
              suppliedName: 'بقالة الأمانة',
            ),
          );
          await tester.pump();
          expect(find.text('بقالة الأمانة'), findsOneWidget);
          expect(
            tester.getSize(find.byType(DashboardHeader)).height,
            greaterThan(guestHeaderHeight),
          );

          // Fresh authenticated user with no usable name -> omits second line.
          await tester.runAsync(
            () => ledgerNameService.syncSession(
              status: LedgerNameSessionStatus.authenticated,
              accountId: 'user-no-name',
              suppliedName: '   ',
            ),
          );
          await tester.pump();
          expect(
            find.byKey(const ValueKey('dashboard-ledger-name')),
            findsNothing,
          );
          expect(
            tester.getSize(find.byType(DashboardHeader)).height,
            closeTo(guestHeaderHeight, 0.1),
          );

          await tester.pumpWidget(const SizedBox());
        }
      },
    );

    testWidgets(
      'failed and successful logout from Settings with dashboard unmounted updates persisted row and remounted header',
      (tester) async {
        final clock = _ControllableDateService(DateTime(2026, 11, 30, 10, 0));
        final greetingService = GreetingService(clock);
        final db = AppDatabase(NativeDatabase.memory());
        final ledgerNameService = LedgerNameService(db.ledgerNameDao);
        final backend = FakeAuthBackend(
          currentUser: const AuthUser(
            id: 'user-a',
            email: 'owner@shop.com',
            shopName: 'بقالة الأمانة',
            emailVerified: true,
          ),
          linkedUserId: 'user-a',
        );
        final sessionCubit = AuthSessionCubit(
          backend,
          SignOutUseCase(backend),
          ConfirmLedgerLinkUseCase(backend),
          ledgerNameService: ledgerNameService,
        );
        addTearDown(() async {
          await sessionCubit.close();
          ledgerNameService.dispose();
          await backend.dispose();
          await db.close();
        });

        await tester.runAsync(sessionCubit.initialize);

        // Mount Settings ONLY (dashboard is unmounted).
        await tester.pumpWidget(
          BlocProvider<AuthSessionCubit>.value(
            value: sessionCubit,
            child: wrapApp(
              locale: const Locale('ar'),
              disableAnimations: true,
              child: const SingleChildScrollView(
                child: AccountSettingsSection(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(DashboardHeader), findsNothing);

        // 1) Failed logout from Settings -> preserves name and DB row.
        backend.signOutResult = const Left(testAuthFailure);
        await tester.tap(find.text('تسجيل الخروج'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.widgetWithText(AppButton, 'تسجيل الخروج'),
          ),
        );
        await tester.pump();
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await ledgerNameService.pendingWork;
        });
        await tester.pumpAndSettle();

        expect(ledgerNameService.currentLedgerName, 'بقالة الأمانة');
        final rowAfterFailedLogout = await tester.runAsync(
          db.ledgerNameDao.readStoredRow,
        );
        expect(rowAfterFailedLogout?.name, 'بقالة الأمانة');

        // Dismiss error dialog.
        await dismissAuthErrorDialog(tester);

        // 2) Successful logout from Settings -> deletes row & hides name.
        backend.signOutResult = const Right(null);
        await tester.tap(find.text('تسجيل الخروج'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.widgetWithText(AppButton, 'تسجيل الخروج'),
          ),
        );
        await tester.pump();
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await ledgerNameService.pendingWork;
        });
        await tester.pumpAndSettle();

        expect(ledgerNameService.currentLedgerName, isNull);
        final rowAfterSuccessLogout = await tester.runAsync(
          db.ledgerNameDao.readStoredRow,
        );
        expect(rowAfterSuccessLogout, isNull);

        // Remount DashboardHeader -> shows only greeting.
        await tester.pumpWidget(
          wrapApp(
            locale: const Locale('ar'),
            child: DashboardHeader(
              greetingService: greetingService,
              ledgerNameService: ledgerNameService,
            ),
          ),
        );
        expect(find.text('صباح الخير يا معلم،'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('dashboard-ledger-name')),
          findsNothing,
        );

        await tester.pumpWidget(const SizedBox());
      },
    );
  });
}
