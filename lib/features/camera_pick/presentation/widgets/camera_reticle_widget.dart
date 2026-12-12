import 'package:flutter/material.dart';

import 'package:pic_color/core/color/color.dart';

/// The ring at the frame's center, filled with the color under it.
class CameraReticleWidget extends StatelessWidget {
  const CameraReticleWidget({super.key, required this.color});

  final ArgbColor? color;

  @override
  Widget build(BuildContext context) {
    final fill = color == null ? Colors.transparent : Color(color!.value);
    // A thin dark ring around the white one keeps it visible on white,
    // without a shadow darkening what is inside.
    return IgnorePointer(
      child: Container(
        width: 76,
        height: 76,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          border: Border.fromBorderSide(
            BorderSide(color: Colors.black38, width: 2),
          ),
        ),
        alignment: Alignment.center,
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ),
    );
  }
}
