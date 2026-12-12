part of 'contrast_cubit.dart';

/// One WCAG level and whether it passes.
class ContrastLevel {
  const ContrastLevel({
    required this.labelKey,
    required this.minimum,
    required this.passes,
  });

  final String labelKey;
  final double minimum;
  final bool passes;

  String get resultKey =>
      passes ? LocaleKeys.contrastPass : LocaleKeys.contrastFail;
}

class ContrastState {
  /// The text color; null when the check is closed.
  final ArgbColor? text;

  /// The color copied last; [copyCount] tells two copies of it apart.
  final ArgbColor? copied;
  final int copyCount;

  const ContrastState({this.text, this.copied, this.copyCount = 0});

  bool get isActive => text != null;

  ContrastResult resultOn(ArgbColor background) =>
      Contrast.between(text!, background.opaque);

  /// AA normal, AA large, AAA normal, AAA large, UI components.
  List<ContrastLevel> levelsOn(ArgbColor background) {
    final result = resultOn(background);
    return [
      ContrastLevel(
        labelKey: LocaleKeys.contrastAaNormal,
        minimum: 4.5,
        passes: result.passesAaNormal,
      ),
      ContrastLevel(
        labelKey: LocaleKeys.contrastAaLarge,
        minimum: 3,
        passes: result.passesAaLarge,
      ),
      ContrastLevel(
        labelKey: LocaleKeys.contrastAaaNormal,
        minimum: 7,
        passes: result.passesAaaNormal,
      ),
      ContrastLevel(
        labelKey: LocaleKeys.contrastAaaLarge,
        minimum: 4.5,
        passes: result.passesAaaLarge,
      ),
      ContrastLevel(
        labelKey: LocaleKeys.contrastUi,
        minimum: 3,
        passes: result.passesUi,
      ),
    ];
  }

  /// The nearest text color that passes AA; null when it already does or
  /// when no lightness can.
  String suggestionTitleKey(ArgbColor background) =>
      suggestionOn(background) == null
      ? LocaleKeys.contrastNoSuggestion
      : LocaleKeys.contrastSuggestion;

  /// Whether to show the suggestion row at all: only when AA fails.
  bool failsOn(ArgbColor background) => !resultOn(background).passesAaNormal;

  ArgbColor? suggestionOn(ArgbColor background) {
    if (resultOn(background).passesAaNormal) return null;
    return Contrast.nearestPassing(text!, background.opaque);
  }

  String hexOf(ArgbColor color) =>
      ColorFormatter.format(color.opaque, ColorFormat.hex);

  ContrastState copyWith({ArgbColor? copied, int? copyCount}) {
    return ContrastState(
      text: text,
      copied: copied ?? this.copied,
      copyCount: copyCount ?? this.copyCount,
    );
  }
}
