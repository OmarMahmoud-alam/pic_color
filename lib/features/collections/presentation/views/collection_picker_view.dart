import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pic_color/core/general/request_status.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/features/collections/presentation/cubit/collection_picker_cubit.dart';
import 'package:pic_color/features/collections/presentation/widgets/name_dialog_widget.dart';
import 'package:pic_color/translate/translate.dart';

/// F17: tick the collections a saved color belongs to.
class CollectionPickerView extends StatelessWidget {
  const CollectionPickerView({super.key});

  Future<void> _create(BuildContext context) async {
    final cubit = context.read<CollectionPickerCubit>();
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
    final cubit = context.read<CollectionPickerCubit>();
    return BlocListener<CollectionPickerCubit, CollectionPickerState>(
      listenWhen: (previous, current) => !previous.saved && current.saved,
      listener: (context, _) {
        if (context.canPop()) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr.collectionsPickerTitle),
          actions: [
            TextButton(
              onPressed: () => unawaited(cubit.save()),
              child: Text(context.tr.collectionsSave),
            ),
          ],
        ),
        body: BlocBuilder<CollectionPickerCubit, CollectionPickerState>(
          buildWhen: (previous, current) =>
              previous.status != current.status ||
              previous.collections != current.collections ||
              previous.selected != current.selected,
          builder: (context, state) {
            if (state.status == RequestStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 32),
              children: [
                for (final collection in state.collections)
                  CheckboxListTile(
                    value: state.isSelected(collection),
                    onChanged: (_) => cubit.toggle(collection),
                    title: Text(collection.name),
                    subtitle: Text(
                      context.tr.collectionsCount(collection.colorCount),
                      style: context.textStyles.hint,
                    ),
                  ),
                ListTile(
                  leading: Icon(
                    Icons.add_rounded,
                    color: context.colors.primary,
                  ),
                  title: Text(
                    context.tr.collectionsNew,
                    style: TextStyle(color: context.colors.primary),
                  ),
                  onTap: () => unawaited(_create(context)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
