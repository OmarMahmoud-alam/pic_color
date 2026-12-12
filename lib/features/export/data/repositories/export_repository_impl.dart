import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'package:pic_color/core/color/color.dart';
import 'package:pic_color/core/error/error_handler.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/network/api_result.dart';
import 'package:pic_color/core/platform/overlay_bridge.dart';
import 'package:pic_color/features/export/data/models/requests/export_requests.dart';
import 'package:pic_color/features/export/domain/entities/export_source.dart';
import 'package:pic_color/features/export/domain/repositories/export_repository.dart';

class ExportRepositoryImpl implements ExportRepository {
  ExportRepositoryImpl(this._library, this._collections, this._bridge);

  final ColorLibraryDataSource _library;
  final CollectionsDataSource _collections;
  final OverlayBridge _bridge;

  @override
  Future<ApiResult<ExportSource?>> load(LoadExportRequest request) =>
      ErrorHandler.guard(() async {
        final seed = request.seed;
        if (seed != null) return _seedSource(seed);
        final collectionId = request.collectionId;
        if (collectionId != null) return _collectionSource(collectionId);
        final id = request.paletteId;
        if (id == null) return null;
        final palettes = await _library.palettes(PalettesRequest(id: id));
        final palette = palettes.firstOrNull;
        if (palette == null) return null;
        return ExportSource(
          palette: ExportPalette.withRoles(
            name: palette.name,
            source: palette.sourcePackage,
            entries: [
              for (final swatch in palette.swatches)
                ExportEntry(color: swatch.color, share: swatch.share),
            ],
          ),
        );
      });

  /// Every color counts the same; roles are guessed as for a palette.
  Future<ExportSource?> _collectionSource(int id) async {
    final request = CollectionColorsRequest(id);
    final collection = await _collections.collection(request);
    if (collection == null) return null;
    final colors = await _collections.colors(request);
    if (colors.isEmpty) return null;
    final seen = <int>{};
    final unique = [
      for (final color in colors)
        if (seen.add(color.color.value)) color.color,
    ];
    return ExportSource(
      palette: ExportPalette.withRoles(
        name: collection.name,
        entries: [
          for (final color in unique)
            ExportEntry(color: color, share: 1 / unique.length),
        ],
      ),
    );
  }

  static ExportSource _seedSource(ArgbColor seed) {
    final scheme = SeedScheme.from(seed);
    return ExportSource(
      seed: scheme,
      palette: ExportPalette(
        name: ColorFormatter.hex(seed),
        entries: [
          for (final role in ThemeRole.values)
            ExportEntry(color: scheme.light[role.name]!, role: role),
        ],
      ),
    );
  }

  @override
  Future<ApiResult<void>> copy(CopyExportRequest request) => ErrorHandler.guard(
    () => Clipboard.setData(ClipboardData(text: request.text)),
  );

  @override
  Future<ApiResult<void>> shareText(ShareExportTextRequest request) =>
      ErrorHandler.guard(() => _bridge.shareText(request.text));

  @override
  Future<ApiResult<void>> shareImage(ShareExportImageRequest request) =>
      ErrorHandler.guard(() async {
        final png = await _render(request.palette);
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile.fromData(png, mimeType: 'image/png', name: 'pic_color.png'),
            ],
            fileNameOverrides: const ['pic_color.png'],
          ),
        );
      });

  @override
  Future<ApiResult<void>> shareAse(ShareExportAseRequest request) =>
      ErrorHandler.guard(() async {
        const name = 'pic_color.ase';
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile.fromData(
                AseEncoder.encode(request.palette),
                mimeType: 'application/octet-stream',
                name: name,
              ),
            ],
            fileNameOverrides: const [name],
          ),
        );
      });

  static const double _width = 1080;
  static const double _bar = 150;
  static const double _header = 140;

  /// One bar per color, its role and code written on it in the color that
  /// reads best (F16). Built from the swatches, never from a captured frame.
  static Future<Uint8List> _render(ExportPalette palette) async {
    final named = PaletteExporter.named(palette);
    final height = _header + named.length * _bar;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..drawRect(
        const ui.Rect.fromLTWH(0, 0, _width, _header),
        ui.Paint()..color = const ui.Color(0xFF0F0F19),
      );
    _text(canvas, palette.name, 0xFFFFFFFF, 52, const ui.Offset(56, 44));
    for (var i = 0; i < named.length; i++) {
      final (name, entry) = named[i];
      final top = _header + i * _bar;
      canvas.drawRect(
        ui.Rect.fromLTWH(0, top, _width, _bar),
        ui.Paint()..color = ui.Color(entry.color.value),
      );
      final ink = Contrast.bestTextOn(entry.color).value;
      _text(
        canvas,
        ColorFormatter.hex(entry.color),
        ink,
        48,
        ui.Offset(56, top + 30),
      );
      _text(canvas, name, ink, 30, ui.Offset(56, top + 92));
    }
    final image = await recorder.endRecording().toImage(
      _width.toInt(),
      height.toInt(),
    );
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return bytes!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  static void _text(
    ui.Canvas canvas,
    String text,
    int color,
    double size,
    ui.Offset at,
  ) {
    final builder =
        ui.ParagraphBuilder(
            ui.ParagraphStyle(textDirection: ui.TextDirection.ltr),
          )
          ..pushStyle(
            ui.TextStyle(
              color: ui.Color(color),
              fontSize: size,
              fontWeight: ui.FontWeight.w600,
            ),
          )
          ..addText(text);
    final paragraph = builder.build()
      ..layout(const ui.ParagraphConstraints(width: _width - 112));
    canvas.drawParagraph(paragraph, at);
  }
}
