import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/collections/router/collections_names.dart';
import 'package:pic_color/features/library/presentation/sections/library_body_section.dart';
import 'package:pic_color/features/library/presentation/sections/library_header_section.dart';
import 'package:pic_color/features/library/presentation/sections/library_listener_section.dart';
import 'package:pic_color/translate/translate.dart';

/// FigCraft 03 Library (F05, F09).
class LibraryView extends StatelessWidget {
  const LibraryView({super.key});

  @override
  Widget build(BuildContext context) {
    return LibraryListenerSection(
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr.libraryTitle,
                        style: context.textStyles.h1,
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: context.tr.collectionsTitle,
                      icon: const Icon(Icons.folder_copy_outlined),
                      onPressed: () =>
                          unawaited(context.push(CollectionsRouterNames.path)),
                    ),
                  ],
                ),
              ),
              const LibraryHeaderSection(),
              const Expanded(child: LibraryBodySection()),
            ],
          ),
        ),
      ),
    );
  }
}
