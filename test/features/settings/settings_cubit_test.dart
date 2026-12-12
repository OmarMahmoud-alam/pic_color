import 'package:flutter_test/flutter_test.dart';
import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/failure.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/settings/settings_requests.dart';
import 'package:pic_color/features/settings/data/models/requests/settings_screen_requests.dart';
import 'package:pic_color/features/settings/domain/repositories/settings_repository.dart';
import 'package:pic_color/features/settings/presentation/cubit/settings_cubit.dart';

class _FakeSettingsRepository implements SettingsRepository {
  AppSettings stored = const AppSettings();
  final List<AppSettings> saves = [];
  bool failSave = false;
  int cleared = 0;

  @override
  String languageCode = 'ar';

  @override
  Future<ApiResult<AppSettings>> read(ReadSettingsRequest request) async =>
      ApiResult.success(stored);

  @override
  Future<ApiResult<void>> save(SaveSettingsRequest request) async {
    if (failSave) return const ApiResult.failure(PlatformFailure());
    saves.add(request.settings);
    stored = request.settings;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> setLanguage(SetLanguageRequest request) async {
    languageCode = request.languageCode;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<String>> version(AppVersionRequest request) async =>
      const ApiResult.success('1.0.0');

  @override
  Future<ApiResult<void>> clearHistory(ClearHistoryRequest request) async {
    cleared++;
    return const ApiResult.success(null);
  }

  /// Languages with an offline voice on the fake device.
  Set<String> voices = {'en'};

  @override
  Future<ApiResult<bool>> hasSpeechVoice(SpeechVoiceRequest request) async =>
      ApiResult.success(voices.contains(request.languageCode));

  @override
  Future<ApiResult<void>> openSpeechSettings(
    OpenSpeechSettingsRequest request,
  ) async => const ApiResult.success(null);
}

void main() {
  late _FakeSettingsRepository repository;

  setUp(() => repository = _FakeSettingsRepository());

  test('loads settings, language and version', () async {
    final cubit = SettingsCubit(repository);
    await cubit.load();
    expect(cubit.state.settings, const AppSettings());
    expect(cubit.state.version, '1.0.0');
    await cubit.close();
  });

  test('each change is saved at once; the same value is not saved', () async {
    final cubit = SettingsCubit(repository);
    await cubit.load();
    await cubit.setFormat(ColorFormat.flutter);
    await cubit.setFormat(ColorFormat.flutter);
    await cubit.setBubbleSize(BubbleSize.large);
    await cubit.setPaletteSize(20);
    expect(repository.saves, hasLength(3));
    expect(repository.stored.paletteSize, 12);
    expect(repository.stored.bubbleSize, BubbleSize.large);
    await cubit.close();
  });

  test('a failed save rolls back and says so', () async {
    final cubit = SettingsCubit(repository);
    await cubit.load();
    repository.failSave = true;
    await cubit.setHaptics(on: false);
    expect(cubit.state.settings.haptics, isTrue);
    expect(cubit.state.notice, SettingsNotice.saveFailed);
    await cubit.close();
  });

  test('language and clear history', () async {
    final cubit = SettingsCubit(repository);
    await cubit.load();
    await cubit.setLanguage('en');
    expect(cubit.state.languageCode, 'en');
    await cubit.clearHistory();
    expect(repository.cleared, 1);
    expect(cubit.state.notice, SettingsNotice.historyCleared);
    await cubit.close();
  });

  test(
    'speech shows the missing voice hint only when on and missing',
    () async {
      final cubit = SettingsCubit(repository);
      await cubit.load();
      expect(cubit.state.voiceMissing, isFalse);
      await cubit.setSpeak(on: true);
      expect(cubit.state.settings.speakColor, isTrue);
      expect(cubit.state.voiceMissing, isTrue);
      await cubit.setLanguage('en');
      expect(cubit.state.voiceMissing, isFalse);
      await cubit.setLanguage('ar');
      await cubit.setSpeak(on: false);
      expect(cubit.state.voiceMissing, isFalse);
      await cubit.close();
    },
  );

  test('shake to capture is off until turned on, then saved', () async {
    final cubit = SettingsCubit(repository);
    await cubit.load();
    expect(cubit.state.settings.shakeToCapture, isFalse);
    await cubit.setShake(on: true);
    expect(repository.stored.shakeToCapture, isTrue);
    await cubit.close();
  });
}
