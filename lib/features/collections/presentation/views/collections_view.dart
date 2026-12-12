import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/collections/presentation/cubit/collections_cubit.dart';
import 'package:pic_color/features/collections/presentation/sections/collections_list_section.dart';
import 'package:pic_color/features/collections/presentation/sections/collections_listener_section.dart';
import 'package:pic_color/features/collections/presentation/widgets/name_dialog_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// F17: the user's collections.
class CollectionsView extends StatelessWidget {
  const CollectionsView({super.key});

  Future<void> _create(BuildContext context) async {
    final cubit = context.read<CollectionsCubit>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => NameDialogWidget(
        title: context.tr.collectionsNew,
        action: context.tr.collectionsCreate,
      ),
    );
    if (name != null) await cubit.create(name);
  }

  @override
  Widget build(BuildContext context) {
    return CollectionsListenerSection(
      child: Scaffold(
        appBar: AppBar(title: Text(context.tr.collectionsTitle)),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => unawaited(_create(context)),
          icon: const Icon(Icons.create_new_folder_rounded),
          label: Text(context.tr.collectionsNew),
        ),
        body: const CollectionsListSection(),
      ),
    );
  }
}
