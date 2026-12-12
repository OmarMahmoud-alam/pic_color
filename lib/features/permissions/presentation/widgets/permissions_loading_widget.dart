import 'package:flutter/material.dart';

/// Shown while the steps are read for the first time.
class PermissionsLoadingWidget extends StatelessWidget {
  const PermissionsLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsetsDirectional.all(32),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
