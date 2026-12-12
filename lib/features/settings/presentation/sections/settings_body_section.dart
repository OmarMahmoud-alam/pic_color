import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/settings/app_settings.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:pic_color/features/settings/presentation/widgets/settings_action_row_widget.dart';
import 'package:pic_color/features/settings/presentation/widgets/settings_choice_chips_widget.dart';
import 'package:pic_color/core/common/widgets/titled_group_widget.dart';
import 'package:pic_color/features/settings/presentation/widgets/settings_toggle_row_widget.dart';
import 'package:pic_color/features/settings/presentation/widgets/settings_voice_missing_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// Every setting of docs/DATA.md §3, grouped like FigCraft 04.
class SettingsBodySection extends StatelessWidget {
  const SettingsBodySection({super.key});

  String _sizeLabel(BuildContext context, BubbleSize size) => switch (size) {
    BubbleSize.small => context.tr.settingsBubbleSmall,
    BubbleSize.medium => context.tr.settingsBubbleMedium,
    BubbleSize.large => context.tr.settingsBubbleLarge,
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) =>
          previous.settings != current.settings ||
          previous.languageCode != current.languageCode ||
          previous.version != current.version ||
          previous.voiceMissing != current.voiceMissing,
      builder: (context, state) {
        final settings = state.settings;
        return ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
          children: [
            TitledGroupWidget(
              title: context.tr.settingsFormatSection,
              children: [
                SettingsChoiceChipsWidget<ColorFormat>(
                  values: ColorFormat.values,
                  selected: settings.format,
                  labelOf: (format) => format.label,
                  ltrLabels: true,
                  onSelected: (format) => unawaited(cubit.setFormat(format)),
                ),
              ],
            ),
            TitledGroupWidget(
              title: context.tr.settingsBubbleSection,
              children: [
                SettingsChoiceChipsWidget<BubbleSize>(
                  values: BubbleSize.values,
                  selected: settings.bubbleSize,
                  labelOf: (size) => _sizeLabel(context, size),
                  onSelected: (size) => unawaited(cubit.setBubbleSize(size)),
                ),
                SettingsToggleRowWidget(
                  icon: Icons.vibration_rounded,
                  title: context.tr.settingsHaptics,
                  hint: context.tr.settingsHapticsHint,
                  value: settings.haptics,
                  onChanged: (on) => unawaited(cubit.setHaptics(on: on)),
                ),
                SettingsToggleRowWidget(
                  icon: Icons.history_toggle_off_rounded,
                  title: context.tr.settingsReopenLastMode,
                  hint: context.tr.settingsReopenLastModeHint,
                  value: settings.reopenLastMode,
                  onChanged: (on) => unawaited(cubit.setReopenLastMode(on: on)),
                ),
                SettingsToggleRowWidget(
                  icon: Icons.vibration_outlined,
                  title: context.tr.settingsShake,
                  hint: context.tr.settingsShakeHint,
                  value: settings.shakeToCapture,
                  onChanged: (on) => unawaited(cubit.setShake(on: on)),
                ),
                SettingsToggleRowWidget(
                  icon: Icons.record_voice_over_outlined,
                  title: context.tr.settingsSpeak,
                  hint: context.tr.settingsSpeakHint,
                  value: settings.speakColor,
                  onChanged: (on) => unawaited(cubit.setSpeak(on: on)),
                ),
                if (state.voiceMissing) const SettingsVoiceMissingWidget(),
              ],
            ),
            TitledGroupWidget(
              title: context.tr.settingsPaletteSection,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.tr.settingsPaletteSize,
                          style: context.textStyles.label,
                        ),
                      ),
                      Text(
                        context.tr.settingsPaletteSizeValue(
                          settings.paletteSize,
                        ),
                        style: context.textStyles.hint,
                      ),
                    ],
                  ),
                ),
                Slider(
                  value: settings.paletteSize.toDouble(),
                  min: AppSettings.minPaletteSize.toDouble(),
                  max: AppSettings.maxPaletteSize.toDouble(),
                  divisions:
                      AppSettings.maxPaletteSize - AppSettings.minPaletteSize,
                  label: '${settings.paletteSize}',
                  onChanged: (value) =>
                      unawaited(cubit.setPaletteSize(value.round())),
                ),
              ],
            ),
            TitledGroupWidget(
              title: context.tr.settingsLanguageSection,
              children: [
                SettingsChoiceChipsWidget<String>(
                  values: const ['ar', 'en'],
                  selected: state.languageCode,
                  labelOf: (code) => code == 'ar' ? 'عربي' : 'English',
                  onSelected: (code) => unawaited(cubit.setLanguage(code)),
                ),
              ],
            ),
            TitledGroupWidget(
              title: context.tr.settingsPrivacySection,
              children: [
                SettingsActionRowWidget(
                  icon: Icons.delete_sweep_outlined,
                  title: context.tr.settingsClearHistory,
                  hint: context.tr.settingsClearHistoryHint,
                  danger: true,
                  onTap: () => unawaited(cubit.clearHistory()),
                ),
              ],
            ),
            TitledGroupWidget(
              title: context.tr.settingsAboutSection,
              children: [
                SettingsActionRowWidget(
                  icon: Icons.shield_outlined,
                  title: state.version == null
                      ? 'Pic Color'
                      : context.tr.settingsVersion(state.version!),
                  hint: context.tr.settingsPrivacyNote,
                ),
              ],
            ),
            Text(
              'Pic Color',
              textAlign: TextAlign.center,
              style: context.textStyles.hint,
            ),
          ],
        );
      },
    );
  }
}
