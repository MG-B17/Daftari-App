import 'package:daftariapp/core/routing/app_routes.dart';
import 'package:daftariapp/core/theme/app_theme.dart';
import 'package:daftariapp/core/utils/app_date_utils.dart';
import 'package:daftariapp/features/dashboard/domain/entities/dashboard_summary_entity.dart';
import 'package:daftariapp/features/dashboard/domain/entities/recent_activity_entity.dart';
import 'package:daftariapp/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:daftariapp/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:daftariapp/features/dashboard/presentation/widgets/recent_activity_row.dart';
import 'package:daftariapp/features/dashboard/presentation/widgets/recent_activity_section.dart';
import 'package:daftariapp/features/transactions/domain/entities/transaction_entity.dart';
import 'package:daftariapp/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _StaticDashboardCubit extends Cubit<DashboardState>
    implements DashboardCubit {
  _StaticDashboardCubit(super.initialState);

  @override
  Future<void> refresh() async {}

  @override
  Future<void> refreshIfDayChanged() async {}
}

void main() {
  setUpAll(AppDateUtils.initialize);

  List<RecentActivityEntity> buildActivities({required bool arabic}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final older = DateTime(2026, 11, 28, 19, 52);
    return [
      RecentActivityEntity(
        id: 'credit-no-note',
        customerId: 'cust-ali',
        customerName: arabic ? 'عم علي' : 'Uncle Ali',
        type: TransactionType.credit,
        amountPiasters: 20000,
        transactionDate: DateTime(today.year, today.month, today.day, 15, 45),
      ),
      RecentActivityEntity(
        id: 'credit-with-note',
        customerId: 'cust-ali',
        customerName: arabic ? 'عم علي' : 'Uncle Ali',
        type: TransactionType.credit,
        amountPiasters: 20000,
        note: arabic
            ? 'ازازة زيت و كيس سكر و كيس مكرونة و شاي العروسة و علبة جبنة بيضاء كبيرة'
            : 'Bottle of oil, bag of sugar, pasta pack, tea box, and a large white cheese carton',
        transactionDate: DateTime(today.year, today.month, today.day, 14, 44),
      ),
      RecentActivityEntity(
        id: 'credit-short-note',
        customerId: 'cust-hassan',
        customerName: arabic ? 'عم حسن' : 'Uncle Hassan',
        type: TransactionType.credit,
        amountPiasters: 1000,
        note: arabic ? 'شيبسي' : 'Chips',
        transactionDate: DateTime(
          yesterday.year,
          yesterday.month,
          yesterday.day,
          17,
          36,
        ),
      ),
      RecentActivityEntity(
        id: 'payment-older',
        customerId: 'cust-mostafa',
        customerName: arabic ? 'مصطفى جلال' : 'Mostafa Galal',
        type: TransactionType.payment,
        amountPiasters: 20000,
        transactionDate: older,
      ),
      RecentActivityEntity(
        id: 'credit-four-digit-blank-note',
        customerId: 'cust-mostafa',
        customerName: arabic ? 'مصطفى جلال' : 'Mostafa Galal',
        type: TransactionType.credit,
        amountPiasters: 100000,
        note: '   ',
        transactionDate: older,
      ),
    ];
  }

  Future<void> mountCard(
    WidgetTester tester, {
    required Locale locale,
    required List<RecentActivityEntity> activities,
    ThemeMode themeMode = ThemeMode.dark,
    Size size = const Size(390, 844),
    double textScale = 1.0,
    ValueChanged<String>? onOpenCustomer,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, _) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: MaterialApp(
            locale: locale,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: RecentActivitySection(
                  activities: activities,
                  updatedLive: true,
                  onOpenCustomer: onOpenCustomer ?? (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final locale in const [Locale('ar'), Locale('en')]) {
    testWidgets(
      '${locale.languageCode}: aligns amount and badge trailing edges identically across rows with and without notes',
      (tester) async {
        final arabic = locale.languageCode == 'ar';
        final activities = buildActivities(arabic: arabic);
        await mountCard(tester, locale: locale, activities: activities);

        final isRtl = arabic;
        double trailingEdge(Rect rect) => isRtl ? rect.left : rect.right;
        double leadingEdge(Rect rect) => isRtl ? rect.right : rect.left;

        final amountEdges = <double>[];
        final badgeEdges = <double>[];

        for (final item in activities) {
          final amountRect = tester.getRect(
            find.byKey(ValueKey('recent-activity-amount-${item.id}')),
          );
          final badgeRect = tester.getRect(
            find.byKey(ValueKey('recent-activity-badge-${item.id}')),
          );
          amountEdges.add(trailingEdge(amountRect));
          badgeEdges.add(trailingEdge(badgeRect));
        }

        // All rows share the exact same directional trailing edge for both amount and badge.
        for (final edge in amountEdges) {
          expect(edge, closeTo(amountEdges.first, 0.1));
        }
        for (final edge in badgeEdges) {
          expect(edge, closeTo(badgeEdges.first, 0.1));
        }
        expect(badgeEdges.first, closeTo(amountEdges.first, 0.1));

        // Note aligns with customer name's directional leading edge and caps at 2 lines.
        final noteRow = activities[1];
        final customerRect = tester.getRect(
          find.byKey(ValueKey('recent-activity-customer-${noteRow.id}')),
        );
        final noteFinder = find.byKey(
          ValueKey('recent-activity-note-${noteRow.id}'),
        );
        final noteRect = tester.getRect(noteFinder);
        expect(leadingEdge(noteRect), closeTo(leadingEdge(customerRect), 0.1));
        final noteWidget = tester.widget<Text>(noteFinder);
        expect(noteWidget.maxLines, 2);
        expect(noteWidget.overflow, TextOverflow.ellipsis);

        // Row with note grows taller than identical row without note.
        final noNoteHeight = tester
            .getSize(
              find.byKey(const ValueKey('dashboard-activity-credit-no-note')),
            )
            .height;
        final withNoteHeight = tester
            .getSize(
              find.byKey(const ValueKey('dashboard-activity-credit-with-note')),
            )
            .height;
        expect(withNoteHeight, greaterThan(noNoteHeight));

        // Whitespace-only note renders no note widget and reserves zero extra space.
        expect(
          find.byKey(
            const ValueKey('recent-activity-note-credit-four-digit-blank-note'),
          ),
          findsNothing,
        );
        final blankNoteHeight = tester
            .getSize(
              find.byKey(
                const ValueKey(
                  'dashboard-activity-credit-four-digit-blank-note',
                ),
              ),
            )
            .height;
        final paymentNoNoteHeight = tester
            .getSize(
              find.byKey(const ValueKey('dashboard-activity-payment-older')),
            )
            .height;
        expect(blankNoteHeight, closeTo(paymentNoNoteHeight, 0.1));

        expect(tester.takeException(), isNull);
      },
    );

    for (final textScale in const [1.0, 1.8, 2.0]) {
      testWidgets(
        '${locale.languageCode} 320px viewport at ${textScale}x text scale renders legible amounts and badges without overflow',
        (tester) async {
          final arabic = locale.languageCode == 'ar';
          final activities = buildActivities(arabic: arabic);
          await mountCard(
            tester,
            locale: locale,
            activities: activities,
            size: const Size(320, 800),
            textScale: textScale,
          );

          expect(tester.takeException(), isNull);
          expect(find.byType(RecentActivityRow), findsNWidgets(5));

          for (final item in activities) {
            final amountFinder = find.byKey(
              ValueKey('recent-activity-amount-${item.id}'),
            );
            final badgeFinder = find.byKey(
              ValueKey('recent-activity-badge-${item.id}'),
            );
            expect(amountFinder, findsOneWidget);
            expect(badgeFinder, findsOneWidget);
            expect(tester.getSize(amountFinder).width, greaterThan(0));
            expect(tester.getSize(badgeFinder).width, greaterThan(0));
          }
        },
      );
    }
  }

  testWidgets('tapping a recent activity row navigates to customer details', (
    tester,
  ) async {
    final activities = buildActivities(arabic: true);
    final dashboardCubit = _StaticDashboardCubit(
      DashboardState(
        loading: false,
        summary: DashboardSummaryEntity(
          totalOwedPiasters: 141000,
          debtorCount: 3,
          todayCollectionsPiasters: 20000,
          topDebtors: const [],
          recentActivity: activities,
        ),
      ),
    );
    addTearDown(dashboardCubit.close);

    String? navigatedCustomerId;
    final router = GoRouter(
      initialLocation: AppRoutes.root,
      routes: [
        GoRoute(
          path: AppRoutes.root,
          name: AppRoutes.rootName,
          builder: (context, state) => BlocProvider<DashboardCubit>.value(
            value: dashboardCubit,
            child: const DashboardScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.customerDetails,
          name: AppRoutes.customerDetailsName,
          builder: (context, state) {
            navigatedCustomerId = state.pathParameters['id'];
            return Scaffold(body: Text('Details: $navigatedCustomerId'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, _) => MaterialApp.router(
          locale: const Locale('ar'),
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final rowFinder = find.byKey(
      const ValueKey('dashboard-activity-credit-with-note'),
    );
    await tester.ensureVisible(rowFinder);
    await tester.pumpAndSettle();
    await tester.tap(rowFinder);
    await tester.pumpAndSettle();

    expect(navigatedCustomerId, 'cust-ali');
    expect(find.text('Details: cust-ali'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
