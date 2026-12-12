import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/inspector/presentation/cubit/highlight_cubit.dart';
import 'package:pic_color/translate/translate.dart';

/// The lit color, how much of the screen it covers, the sensitivity slider
/// and ✕ (F11).
class HighlightBarWidget extends StatelessWidget {
  const HighlightBarWidget({
    super.key,
    required this.state,
    required this.onThreshold,
    required this.onClose,
  });

  final HighlightState state;
  final ValueChanged<double> onThreshold;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final target = state.target!;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 6, 4),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Color(target.opaque.value),
                  shape: BoxShape.circle,
                  border: Border.all(color: context.colors.border),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.hex,
                      textDirection: TextDirection.ltr,
                      style: context.textStyles.label,
                    ),
                    Text(
                      state.status.isLoading
                          ? context.tr.highlightLoading
                          : context.tr.highlightLit(state.litLabel),
                      style: context.textStyles.hint,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: context.tr.highlightOff,
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                context.tr.highlightThreshold,
                style: context.textStyles.hint,
              ),
              Expanded(
                child: Slider(
                  value: state.threshold,
                  min: HighlightState.minThreshold,
                  max: HighlightState.maxThreshold,
                  label: state.threshold.round().toString(),
                  divisions:
                      (HighlightState.maxThreshold -
                              HighlightState.minThreshold)
                          .round(),
                  onChanged: onThreshold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
