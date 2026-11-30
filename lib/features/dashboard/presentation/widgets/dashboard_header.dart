import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/date/date_service.dart';
import '../../../../core/services/greeting/greeting_service.dart';
import '../../../../core/services/ledger_name/ledger_name_service.dart';

class DashboardHeader extends StatefulWidget {
  const DashboardHeader({
    super.key,
    this.greetingService,
    this.ledgerNameService,
  });

  final GreetingService? greetingService;
  final LedgerNameService? ledgerNameService;

  @override
  State<DashboardHeader> createState() => _DashboardHeaderState();
}

class _DashboardHeaderState extends State<DashboardHeader>
    with WidgetsBindingObserver {
  late GreetingService _greetingService;
  LedgerNameService? _ledgerNameService;
  late GreetingPeriod _period;
  Timer? _boundaryTimer;

  @override
  void initState() {
    super.initState();
    _greetingService = _resolveGreetingService();
    _ledgerNameService = _resolveLedgerNameService();
    WidgetsBinding.instance.addObserver(this);
    final snapshot = _greetingService.evaluate();
    _period = snapshot.period;
    _scheduleTimer(snapshot.durationUntilNextBoundary);
  }

  @override
  void didUpdateWidget(covariant DashboardHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.greetingService != oldWidget.greetingService) {
      _greetingService = _resolveGreetingService();
      _refreshGreeting();
    }
    if (widget.ledgerNameService != oldWidget.ledgerNameService) {
      _ledgerNameService = _resolveLedgerNameService();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _refreshGreeting();
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        _cancelTimer();
      case AppLifecycleState.inactive:
        break;
    }
  }

  GreetingService _resolveGreetingService() {
    if (widget.greetingService != null) return widget.greetingService!;
    if (sl.isRegistered<GreetingService>()) return sl<GreetingService>();
    final dateService = sl.isRegistered<DateService>()
        ? sl<DateService>()
        : SystemDateService();
    return GreetingService(dateService);
  }

  LedgerNameService? _resolveLedgerNameService() {
    if (widget.ledgerNameService != null) return widget.ledgerNameService;
    if (sl.isRegistered<LedgerNameService>()) return sl<LedgerNameService>();
    return null;
  }

  void _refreshGreeting() {
    final snapshot = _greetingService.evaluate();
    _scheduleTimer(snapshot.durationUntilNextBoundary);
    if (mounted && snapshot.period != _period) {
      setState(() => _period = snapshot.period);
    }
  }

  void _scheduleTimer(Duration delay) {
    _cancelTimer();
    _boundaryTimer = Timer(delay, () {
      if (!mounted) return;
      _refreshGreeting();
    });
  }

  void _cancelTimer() {
    _boundaryTimer?.cancel();
    _boundaryTimer = null;
  }

  String _greetingText(BuildContext context) => switch (_period) {
    GreetingPeriod.morning => context.l10n.dashboardGreetingMorning,
    GreetingPeriod.afternoon => context.l10n.dashboardGreetingAfternoon,
    GreetingPeriod.evening => context.l10n.dashboardGreetingEvening,
  };

  @override
  void dispose() {
    _cancelTimer();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ledgerNameService = _ledgerNameService;
    if (ledgerNameService == null) {
      return _buildColumn(context, null);
    }
    return ValueListenableBuilder<String?>(
      valueListenable: ledgerNameService.ledgerNameListenable,
      builder: (context, ledgerName, _) => _buildColumn(context, ledgerName),
    );
  }

  Widget _buildColumn(BuildContext context, String? ledgerName) {
    final trimmedName = ledgerName?.trim();
    final hasLedgerName = trimmedName != null && trimmedName.isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_greetingText(context), key: const ValueKey('dashboard-greeting')),
        if (hasLedgerName)
          Text(
            trimmedName,
            key: const ValueKey('dashboard-ledger-name'),
            style: context.textTheme.titleLarge,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}
