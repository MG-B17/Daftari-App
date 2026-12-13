import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/error_handler.dart';
import '../../../../core/services/seasonal_icon/seasonal_icon_service.dart';
import '../../domain/usecases/change_language_usecase.dart';
import '../../domain/usecases/get_settings_usecase.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(
    GetSettingsUseCase getSettings,
    this._changeLanguage,
    this._errorHandler, {
    SeasonalIconService? seasonalIconService,
  }) : _seasonalIconService = seasonalIconService,
       super(_initialState(getSettings, seasonalIconService)) {
    _persistedLocaleCode = state.localeCode;
    _persistedSeasonalIconEnabled = state.seasonalIconEnabled;
  }

  final ChangeLanguageUseCase _changeLanguage;
  final ErrorHandler _errorHandler;
  final SeasonalIconService? _seasonalIconService;
  late String _persistedLocaleCode;
  late bool _persistedSeasonalIconEnabled;
  int _requestId = 0;
  int _persistedRequestId = 0;
  bool _latestRequestFailed = false;
  int _seasonalIconRequestId = 0;
  int _persistedSeasonalIconRequestId = 0;
  bool _latestSeasonalIconFailed = false;

  static SettingsState _initialState(
    GetSettingsUseCase getSettings,
    SeasonalIconService? seasonalIconService,
  ) {
    var localeCode = 'ar';
    try {
      localeCode = getSettings().localeCode;
    } catch (_) {}
    var seasonalIconEnabled = false;
    try {
      seasonalIconEnabled = seasonalIconService?.isEnabled ?? false;
    } catch (_) {}
    return SettingsState(
      localeCode: localeCode,
      seasonalIconEnabled: seasonalIconEnabled,
    );
  }

  Future<void> setLocaleCode(String localeCode) async {
    if (localeCode == state.localeCode) return;
    final requestId = ++_requestId;
    _latestRequestFailed = false;
    emit(state.copyWith(localeCode: localeCode, hasError: false));
    try {
      await _changeLanguage(localeCode);
      if (requestId > _persistedRequestId) {
        _persistedRequestId = requestId;
        _persistedLocaleCode = localeCode;
        if (!isClosed && _latestRequestFailed) {
          emit(
            state.copyWith(
              localeCode: _persistedLocaleCode,
              hasError: state.hasError,
            ),
          );
        }
      }
    } catch (error) {
      if (!isClosed && requestId == _requestId) {
        _latestRequestFailed = true;
        emit(state.copyWith(localeCode: _persistedLocaleCode, hasError: true));
      }
      await _errorHandler.handle(error);
    }
  }

  Future<void> setSeasonalIconEnabled(bool enabled) async {
    final service = _seasonalIconService;
    if (service == null || enabled == state.seasonalIconEnabled) return;
    final requestId = ++_seasonalIconRequestId;
    _latestSeasonalIconFailed = false;
    emit(state.copyWith(seasonalIconEnabled: enabled, hasError: false));
    try {
      await service.setEnabled(enabled);
      if (requestId > _persistedSeasonalIconRequestId) {
        _persistedSeasonalIconRequestId = requestId;
        _persistedSeasonalIconEnabled = enabled;
        if (!isClosed && _latestSeasonalIconFailed) {
          emit(
            state.copyWith(
              seasonalIconEnabled: _persistedSeasonalIconEnabled,
              hasError: state.hasError,
            ),
          );
        }
      }
    } catch (error) {
      if (!isClosed && requestId == _seasonalIconRequestId) {
        _latestSeasonalIconFailed = true;
        emit(
          state.copyWith(
            seasonalIconEnabled: _persistedSeasonalIconEnabled,
            hasError: true,
          ),
        );
      }
      await _errorHandler.handle(error);
    }
  }
}
