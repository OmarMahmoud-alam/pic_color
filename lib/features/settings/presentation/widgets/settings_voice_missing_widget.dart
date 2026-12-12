import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:pic_color/translate/translate.dart';

/// Under "speak the color name" when the device has no offline voice for
/// the app's language: why nothing is said, and where to get one.
class SettingsVoiceMissingWidget extends StatefulWidget {
  const SettingsVoiceMissingWidget({super.key});

  @override
  State<SettingsVoiceMissingWidget> createState() =>
      _SettingsVoiceMissingWidgetState();
}

class _SettingsVoiceMissingWidgetState extends State<SettingsVoiceMissingWidget>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Back from the system settings: check again.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(context.read<SettingsCubit>().recheckVoice());
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 40, bottom: 8),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: colors.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.tr.settingsSpeakNoVoice,
              style: context.textStyles.hint.copyWith(color: colors.warning),
            ),
          ),
          TextButton(
            onPressed: () =>
                unawaited(context.read<SettingsCubit>().openSpeechSettings()),
            child: Text(context.tr.settingsSpeakGetVoice),
          ),
        ],
      ),
    );
  }
}
