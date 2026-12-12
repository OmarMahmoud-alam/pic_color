import 'package:material_color_utilities/material_color_utilities.dart'
    show Hct;

import '../argb_color.dart';
import '../contrast.dart';
import 'export_palette.dart';

/// Suggests a dark version of a light palette (F35): each color keeps its
/// HCT hue and chroma, its tone flips. Every color but the surface ends up
/// at least 4.5:1 (AA) on the new surface.
abstract final class DarkMode {
  /// M3's dark surface tone.
  static const double surfaceTone = 6;

  /// Colorful colors stay at least this light on dark, like M3's tone 80
  /// accents, so they don't turn muddy.
  static const double accentTone = 70;

  static ExportPalette of(ExportPalette palette) {
    final surfaceIndex = _surfaceIndex(palette);
    final surface = _flip(palette.entries[surfaceIndex].color, surface: true);
    return ExportPalette(
      name: palette.name,
      source: palette.source,
      entries: [
        for (final (i, entry) in palette.entries.indexed)
          ExportEntry(
            color: i == surfaceIndex
                ? surface
                : _readable(_flip(entry.color), surface),
            share: entry.share,
            role: entry.role,
          ),
      ],
    );
  }

  /// The `surface`, else the lightest color.
  static int _surfaceIndex(ExportPalette palette) {
    final entries = palette.entries;
    final marked = entries.indexWhere((e) => e.role == ThemeRole.surface);
    if (marked >= 0) return marked;
    var best = 0;
    for (var i = 1; i < entries.length; i++) {
      if (Contrast.relativeLuminance(entries[i].color) >
          Contrast.relativeLuminance(entries[best].color)) {
        best = i;
      }
    }
    return best;
  }

  static ArgbColor _flip(ArgbColor color, {bool surface = false}) {
    final hct = Hct.fromInt(color.opaque.value);
    final double tone;
    if (surface) {
      tone = surfaceTone;
    } else if (hct.chroma >= 16) {
      tone = (100 - hct.tone).clamp(accentTone, 90).toDouble();
    } else {
      tone = 100 - hct.tone;
    }
    return ArgbColor(Hct.from(hct.hue, hct.chroma, tone).toInt());
  }

  /// Raises the tone until [color] reads at AA on [surface].
  static ArgbColor _readable(ArgbColor color, ArgbColor surface) {
    final hct = Hct.fromInt(color.value);
    var tone = hct.tone;
    var out = color;
    while (!Contrast.between(out, surface).passesAaNormal && tone < 100) {
      tone = (tone + 2).clamp(0, 100).toDouble();
      out = ArgbColor(Hct.from(hct.hue, hct.chroma, tone).toInt());
    }
    return out;
  }
}
