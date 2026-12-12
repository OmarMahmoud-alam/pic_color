import 'package:flutter/material.dart';
import 'package:pic_color/core/common/widgets/form/app_form.dart';
import 'package:pic_color/core/theme/theme.dart';
import 'package:pic_color/translate/translate.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, GlobalKey<FormState> formKey) {
  return MaterialApp(
    theme: AppTheme.build(AppThemes.defaultTheme),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocale.supported,
    locale: AppLocale.english,
    home: Scaffold(
      body: Form(key: formKey, child: child),
    ),
  );
}

void main() {
  testWidgets('AppTextField required blocks empty submit', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      _host(const AppTextField(label: 'Name', isRequired: true), formKey),
    );
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('This field is required'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Omar');
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('AppDropdownField shows label and hint', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      _host(
        AppDropdownField<int>(
          label: 'City',
          items: const [AppDropdownItem(value: 1, label: 'Riyadh')],
          onChanged: (_) {},
        ),
        formKey,
      ),
    );
    expect(find.text('City'), findsOneWidget);
    expect(find.text('Select'), findsOneWidget);
  });

  testWidgets('AppDateField required + picks a date', (tester) async {
    final formKey = GlobalKey<FormState>();
    DateTime? picked;
    await tester.pumpWidget(
      _host(
        AppDateField(isRequired: true, onChanged: (d) => picked = d),
        formKey,
      ),
    );
    expect(formKey.currentState!.validate(), isFalse);
    await tester.tap(find.byType(AppPickerField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(picked, isNotNull);
    expect(formKey.currentState!.validate(), isTrue);
  });

  test('LocationValue round-trips json and falls back to coordinates', () {
    const value = LocationValue(latitude: 24.7136, longitude: 46.6753);
    expect(value.display, '24.71360, 46.67530');
    final json = value.toJson();
    expect(LocationValue.fromJson(json).latitude, 24.7136);
  });
}
