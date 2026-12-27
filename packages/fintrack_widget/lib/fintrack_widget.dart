import 'package:flutter/services.dart';

const _channel = MethodChannel('app.fintrack/widget');

/// Null clears the widget.
Future<void> updateHomeWidget(Map<String, String>? data) =>
    _channel.invokeMethod('update', data);
