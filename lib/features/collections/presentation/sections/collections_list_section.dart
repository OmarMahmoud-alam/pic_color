import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/common/widgets/app_placeholder_widget.dart';
import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/library/library.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/collections/presentation/cubit/collections_cubit.dart';
import 'package:pic_color/features/collections/presentation/widgets/collection_card_widget.dart';
import 'package:pic_color/features/collections/presentation/widgets/delete_collection_dialog_widget.dart';
import 'package:pic_color/features/collections/presentation/widgets/name_dialog_widget.dart';
import 'package:pic_color/features/collections/router/collections_names.dart';
import 'package:pic_color/translate/translate.dart';

/// The collections, dragged to sort (F17).
class CollectionsListSection extends StatelessWidget {
  const CollectionsListSection({super.key});

  Future<void> _menu(
    BuildContext context,
    ColorCollection collection,
    CollectionMenu action,
  ) async {
    final cubit = context.read<CollectionsCubit>();
    switch (action) {
      case CollectionMenu.rename:
        final name = await showDialog<String>(
          context: context,
          builder: (_) => NameDialogWidget(
            title: context.tr.collectionsRename,
            action: context.tr.collectionsSave,
            initial: collection.name,
          ),
        );
        if (name != null) await cubit.rename(collection, name);
      case CollectionMenu.delete:
        final sure = await showDialog<bool>(
          context: context,
          builder: (_) => DeleteCollectionDialogWidget(name: collection.name),
        );
        if (sure ?? false) await cubit.delete(collection);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CollectionsCubit>();
    return BlocBuilder<CollectionsCubit, CollectionsState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.collections != current.collections,
      builder: (context, state) {
        if (state.status == RequestStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.isEmpty) {
          return AppPlaceholderWidget(
            icon: Icons.folder_open_rounded,
            title: context.tr.collectionsEmpty,
            message: context.tr.collectionsEmptyHint,
          );
        }
        return ReorderableListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          buildDefaultDragHandles: false,
          header: Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 12),
            child: Text(
              context.tr.collectionsDragHint,
              style: context.textStyles.hint,
            ),
          ),
          itemCount: state.collections.length,
          onReorderItem: (from, to) => unawaited(cubit.reorder(from, to)),
          itemBuilder: (context, index) {
            final collection = state.collections[index];
            return CollectionCardWidget(
              key: ValueKey(collection.id),
              collection: collection,
              index: index,
              countLabel: context.tr.collectionsCount(collection.colorCount),
              renameLabel: context.tr.collectionsRename,
              deleteLabel: context.tr.collectionsDelete,
              onTap: () => unawaited(
                context.push(CollectionsRouterNames.collection(collection.id)),
              ),
              onMenu: (action) => unawaited(_menu(context, collection, action)),
            );
          },
        );
      },
    );
  }
}
