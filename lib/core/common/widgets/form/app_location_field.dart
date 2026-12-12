import 'package:flutter/material.dart';

import 'package:pic_color/translate/translate.dart';
import 'app_picker_field.dart';

/// A picked place: coordinates plus the human-readable address shown in the
/// field. Plain value object — lives with the widget because every feature
/// that picks a location needs exactly this and nothing more.
class LocationValue {
  const LocationValue({
    required this.latitude,
    required this.longitude,
    this.address,
  });

  final double latitude;
  final double longitude;
  final String? address;

  String get display => address?.isNotEmpty == true
      ? address!
      : '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';

  Map<String, dynamic> toJson() => {
    'lat': latitude,
    'lng': longitude,
    if (address != null) 'address': address,
  };

  factory LocationValue.fromJson(Map<String, dynamic> json) => LocationValue(
    latitude: (json['lat'] as num).toDouble(),
    longitude: (json['lng'] as num).toDouble(),
    address: json['address'] as String?,
  );
}

/// Location picker field. The widget owns none of the map or GPS logic —
/// the feature passes:
/// - [onPick]: opens your map/search screen and returns the chosen place
///   (or `null` when dismissed);
/// - [onUseCurrentLocation] (optional): resolves the device position (via
///   the location service once it is enabled) — shows a "my location"
///   button in the field.
///
/// Participates in `Form.validate()` through [isRequired]/[validator].
class AppLocationField extends FormField<LocationValue> {
  AppLocationField({
    super.key,
    LocationValue? value,
    required ValueChanged<LocationValue?> onChanged,
    required Future<LocationValue?> Function(
      BuildContext context,
      LocationValue? current,
    )
    onPick,
    Future<LocationValue?> Function()? onUseCurrentLocation,
    String? label,
    String? hint,
    bool isRequired = false,
    super.enabled = true,
    FormFieldValidator<LocationValue>? validator,
    super.autovalidateMode,
  }) : super(
         initialValue: value,
         validator: (location) {
           if (isRequired && location == null) return _requiredMessage;
           return validator?.call(location);
         },
         builder: (state) {
           final context = state.context;

           void set(LocationValue? location) {
             if (location == null) return;
             state.didChange(location);
             onChanged(location);
           }

           return AppPickerField(
             onTap: () async => set(await onPick(context, state.value)),
             label: label,
             isRequired: isRequired,
             enabled: enabled,
             hint: hint ?? context.tr.formSelectLocation,
             display: state.value?.display,
             errorText: state.errorText == _requiredMessage
                 ? context.tr.formRequired
                 : state.errorText,
             prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
             trailing: Row(
               mainAxisSize: MainAxisSize.min,
               children: [
                 if (onUseCurrentLocation != null && enabled)
                   IconButton(
                     tooltip: context.tr.formUseCurrentLocation,
                     icon: const Icon(Icons.my_location, size: 20),
                     onPressed: () async => set(await onUseCurrentLocation()),
                   ),
                 if (state.value != null && enabled)
                   IconButton(
                     tooltip: context.tr.formRemove,
                     icon: const Icon(Icons.close, size: 20),
                     onPressed: () {
                       state.didChange(null);
                       onChanged(null);
                     },
                   )
                 else
                   const Icon(Icons.map_outlined, size: 22),
               ],
             ),
           );
         },
       );

  static const String _requiredMessage = '__required__';
}
