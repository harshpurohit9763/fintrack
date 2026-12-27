import 'package:fintrack/app.dart';
import 'package:fintrack/core/constants/app_strings.dart';
import 'package:fintrack/core/widgets/display.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('startup error is a centred card that names the right cause', (t) async {
    t.view.physicalSize = const Size(400, 860);
    t.view.devicePixelRatio = 1;
    t.view.padding = const FakeViewPadding(top: 50);
    addTearDown(t.view.reset);
    await t.pumpWidget(const StartupFailedApp(keyMissing: false));
    final card = t.getRect(find.byType(EmptyState));
    expect(card.height, lessThan(430));
    expect(card.top, greaterThan(200));
    expect(find.text(AppStrings.startupFailedBody), findsOneWidget);
    await t.pumpWidget(const StartupFailedApp(keyMissing: true));
    expect(find.text(AppStrings.startupNoKey), findsOneWidget);
  });
}
