import 'dart:async';

import 'package:flutter/material.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';

/// Four arrows that move the pick one pixel; holding one repeats (F03).
/// Laid out left-to-right in every language: they are screen directions.
class NudgePadWidget extends StatelessWidget {
  const NudgePadWidget({super.key, required this.onNudge});

  final void Function(int dx, int dy) onNudge;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _NudgeButton(
            icon: Icons.keyboard_arrow_left_rounded,
            tooltip: context.tr.pickerNudgeLeft,
            onStep: () => onNudge(-1, 0),
          ),
          _NudgeButton(
            icon: Icons.keyboard_arrow_up_rounded,
            tooltip: context.tr.pickerNudgeUp,
            onStep: () => onNudge(0, -1),
          ),
          _NudgeButton(
            icon: Icons.keyboard_arrow_down_rounded,
            tooltip: context.tr.pickerNudgeDown,
            onStep: () => onNudge(0, 1),
          ),
          _NudgeButton(
            icon: Icons.keyboard_arrow_right_rounded,
            tooltip: context.tr.pickerNudgeRight,
            onStep: () => onNudge(1, 0),
          ),
        ],
      ),
    );
  }
}

class _NudgeButton extends StatefulWidget {
  const _NudgeButton({
    required this.icon,
    required this.tooltip,
    required this.onStep,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onStep;

  @override
  State<_NudgeButton> createState() => _NudgeButtonState();
}

class _NudgeButtonState extends State<_NudgeButton> {
  static const Duration _repeat = Duration(milliseconds: 60);
  Timer? _timer;

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(_repeat, (_) => widget.onStep());
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Semantics, not Tooltip: a tooltip would fight the long press.
    return Semantics(
      button: true,
      label: widget.tooltip,
      child: GestureDetector(
        onTap: widget.onStep,
        onLongPressStart: (_) => _start(),
        onLongPressEnd: (_) => _stop(),
        onLongPressCancel: _stop,
        child: Container(
          width: 40,
          height: 48,
          margin: const EdgeInsetsDirectional.only(end: 4),
          decoration: BoxDecoration(
            color: context.colors.surfaceMuted,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(widget.icon, color: context.colors.textPrimary),
        ),
      ),
    );
  }
}
