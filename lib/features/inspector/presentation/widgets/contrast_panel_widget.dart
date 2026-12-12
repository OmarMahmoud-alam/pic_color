import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/inspector/presentation/cubit/contrast_cubit.dart';
import 'package:pic_color/features/inspector/presentation/widgets/contrast_level_widget.dart';
import 'package:pic_color/features/inspector/presentation/widgets/contrast_slot_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// The contrast check (F13): text vs the color under the eyedropper, the
/// ratio, every WCAG level, a preview and, when AA fails, the nearest fix.
class ContrastPanelWidget extends StatelessWidget {
  const ContrastPanelWidget({
    super.key,
    required this.state,
    required this.background,
    required this.onCopy,
    required this.onUseCurrent,
    required this.onClose,
  });

  final ContrastState state;

  /// The color under the eyedropper, live.
  final ArgbColor background;
  final ValueChanged<ArgbColor> onCopy;
  final VoidCallback onUseCurrent;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final text = state.text!;
    final result = state.resultOn(background);
    final suggestion = state.suggestionOn(background);
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr.contrastTitle,
                  style: context.textStyles.title,
                ),
              ),
              Text(
                result.label,
                textDirection: TextDirection.ltr,
                style: context.textStyles.title.copyWith(
                  color: result.passesAaNormal
                      ? context.colors.success
                      : context.colors.error,
                ),
              ),
              IconButton(
                tooltip: context.tr.contrastClose,
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: ContrastSlotWidget(
                  title: context.tr.contrastText,
                  color: text,
                  hex: state.hexOf(text),
                ),
              ),
              Expanded(
                child: ContrastSlotWidget(
                  title: context.tr.contrastBackground,
                  color: background,
                  hex: state.hexOf(background),
                  hint: context.tr.contrastBackgroundHint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Color(background.opaque.value),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.colors.border),
            ),
            child: Text(
              context.tr.contrastPreview,
              style: context.textStyles.label.copyWith(
                color: Color(text.value),
              ),
            ),
          ),
          const SizedBox(height: 6),
          for (final level in state.levelsOn(background))
            ContrastLevelWidget(level: level),
          if (state.failsOn(background)) ...[
            const SizedBox(height: 6),
            Text(
              state.suggestionTitleKey(background).tr(context),
              style: context.textStyles.hint.copyWith(fontSize: 12),
            ),
            if (suggestion != null)
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => onCopy(suggestion),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Color(suggestion.value),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: context.colors.border),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        state.hexOf(suggestion),
                        textDirection: TextDirection.ltr,
                        style: context.textStyles.label,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        Contrast.between(suggestion, background.opaque).label,
                        textDirection: TextDirection.ltr,
                        style: context.textStyles.hint,
                      ),
                      const Spacer(),
                      Icon(
                        state.copied == suggestion
                            ? Icons.check_rounded
                            : Icons.copy_rounded,
                        size: 18,
                        color: context.colors.textPrimary,
                      ),
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: onUseCurrent,
            icon: const Icon(Icons.swap_vert_rounded),
            label: Text(context.tr.contrastUseCurrent),
          ),
        ],
      ),
    );
  }
}
