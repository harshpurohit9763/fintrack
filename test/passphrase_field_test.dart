import 'package:fintrack/core/constants/app_strings.dart';
import 'package:fintrack/core/theme/app_icons.dart';
import 'package:fintrack/core/theme/app_theme.dart';
import 'package:fintrack/core/widgets/controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('eye icon shows and hides only its own passphrase', (t) async {
    final one = TextEditingController(), two = TextEditingController();
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Column(children: [
          AppField(label: AppStrings.passphrase, controller: one, obscure: true),
          AppField(label: AppStrings.passphraseAgain, controller: two, obscure: true),
          AppField(label: AppStrings.amount, controller: TextEditingController(), money: true),
        ]),
      ),
    ));
    TextField field(int i) => t.widget<TextField>(find.byType(TextField).at(i));

    await t.enterText(find.byType(TextField).first, 'monsoon42');
    expect(find.byIcon(AppIcons.show), findsNWidgets(2));
    expect([field(0).obscureText, field(1).obscureText, field(2).obscureText], [true, true, false]);

    await t.tap(find.byIcon(AppIcons.show).first);
    await t.pump();
    expect([field(0).obscureText, field(1).obscureText], [false, true]);
    expect(one.text, 'monsoon42');
    expect(field(0).enableSuggestions, isFalse);

    await t.tap(find.byIcon(AppIcons.hide));
    await t.pump();
    expect(field(0).obscureText, isTrue);
  });
}
