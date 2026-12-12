import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/features/collections/presentation/cubit/collection_cubit.dart';
import 'package:pic_color/features/collections/presentation/sections/collection_colors_section.dart';
import 'package:pic_color/features/collections/presentation/sections/collection_listener_section.dart';
import 'package:pic_color/features/collections/presentation/widgets/delete_collection_dialog_widget.dart';
import 'package:pic_color/features/collections/presentation/widgets/name_dialog_widget.dart';
import 'package:pic_color/features/export/router/export_names.dart';
import 'package:pic_color/translate/translate.dart';

/// F17: one collection's colors, with export and rename.
class CollectionView extends StatelessWidget {
  const CollectionView({super.key});

  Future<void> _rename(BuildContext context) async {
    final cubit = context.read<CollectionCubit>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => NameDialogWidget(
        title: context.tr.collectionsRename,
        action: context.tr.collectionsSave,
        initial: cubit.state.name,
      ),
    );
    if (name != null) await cubit.rename(name);
  }

  Future<void> _delete(BuildContext context) async {
    final cubit = context.read<CollectionCubit>();
    final sure = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteCollectionDialogWidget(name: cubit.state.name),
    );
    if (sure ?? false) await cubit.delete();
  }

  @override
  Widget build(BuildContext context) {
    return CollectionListenerSection(
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<CollectionCubit, CollectionState>(
            buildWhen: (previous, current) => previous.name != current.name,
            builder: (context, state) => Text(state.name),
          ),
          actions: [
            BlocBuilder<CollectionCubit, CollectionState>(
              buildWhen: (previous, current) =>
                  previous.colors.isEmpty != current.colors.isEmpty,
              builder: (context, state) => IconButton(
                tooltip: context.tr.exportOpen,
                icon: const Icon(Icons.ios_share_rounded),
                onPressed: state.colors.isEmpty
                    ? null
                    : () => unawaited(
                        context.push(ExportRouterNames.collection(state.id)),
                      ),
              ),
            ),
            IconButton(
              tooltip: context.tr.collectionsRename,
              icon: const Icon(Icons.edit_rounded),
              onPressed: () => unawaited(_rename(context)),
            ),
            IconButton(
              tooltip: context.tr.collectionsDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => unawaited(_delete(context)),
            ),
          ],
        ),
        body: const CollectionColorsSection(),
      ),
    );
  }
}
