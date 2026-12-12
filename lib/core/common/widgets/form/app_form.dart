/// Form kit — the only inputs the app uses. Every field shares
/// [AppInputDecoration], sits inside a `Form`, and supports `label`,
/// `hint`, `required`, `enabled` and `validator`.
///
/// | Need                    | Widget                                   |
/// |-------------------------|------------------------------------------|
/// | Free text / password    | `AppTextField` / `.password` / `.multiline` |
/// | Date                    | `AppDateField`                           |
/// | Image or file upload    | `AppFileField` (`kind: image | file`)    |
/// | Location (map pick)     | `AppLocationField` + `LocationValue`      |
/// | Single choice           | `AppDropdownField<T>` + `AppDropdownItem` |
/// | Search box              | `AppSearchField`                         |
/// | Terms / opt-in          | `AppCheckboxField`                       |
/// | Any tap-to-pick input   | `AppPickerField` (build a new field on it) |
library;

export 'app_checkbox_field.dart';
export 'app_date_field.dart';
export 'app_dropdown_field.dart';
export 'app_file_field.dart';
export 'app_form_label.dart';
export 'app_input_decoration.dart';
export 'app_location_field.dart';
export 'app_picker_field.dart';
export 'app_search_field.dart';
export 'app_text_field.dart';
