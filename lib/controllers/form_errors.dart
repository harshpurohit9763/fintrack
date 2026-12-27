import 'package:flutter/widgets.dart';
import 'package:get/get.dart' hide Value;

/// Field errors that go away as soon as the field they belong to changes.
mixin FormErrors on GetxController {
  final errors = <String, String>{}.obs;

  void watchFields({
    Map<String, TextEditingController> text = const {},
    Map<String, RxInterface<Object?>> choices = const {},
  }) {
    text.forEach((key, c) {
      var last = c.text;
      c.addListener(() {
        if (c.text == last) return;
        last = c.text;
        errors.remove(key);
      });
    });
    choices.forEach((key, rx) => ever(rx, (_) => errors.remove(key)));
  }
}
