import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_constants.dart';
import '../constants/app_strings.dart';
import '../theme/app_theme.dart';
import 'controls.dart';
import 'surfaces.dart';

enum ToastTone { good, bad, info }

/// Every toast, dialog and sheet in the app is made here.
abstract final class AppOverlay {
  static OverlayEntry? _toast;

  static void toast(String text, {ToastTone tone = ToastTone.good}) {
    final overlay = Get.key.currentState?.overlay;
    if (overlay == null) return;
    _toast?.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
        builder: (_) => _Toast(
            text: text,
            tone: tone,
            onDone: () {
              if (_toast != entry) return;
              entry.remove();
              _toast = null;
            }));
    _toast = entry;
    overlay.insert(entry);
  }

  static Future<bool> confirm({
    required String title,
    required String body,
    required String action,
    bool danger = false,
  }) async =>
      await _dialog<bool>(Builder(
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.t.heading),
            const SizedBox(height: AppDimens.xs),
            Text(body, style: context.t.body.copyWith(color: context.c.inkSoft)),
            const SizedBox(height: AppDimens.lg),
            Row(children: [
              Expanded(
                  child: AppButton(
                      label: AppStrings.cancel,
                      kind: ButtonKind.soft,
                      onTap: () => Navigator.pop(context, false))),
              const SizedBox(width: AppDimens.sm),
              Expanded(
                  child: AppButton(
                      label: action,
                      kind: danger ? ButtonKind.danger : ButtonKind.primary,
                      onTap: () => Navigator.pop(context, true))),
            ]),
          ],
        ),
      )) ??
      false;

  static Future<T?> _dialog<T>(Widget child) => showGeneralDialog<T>(
        context: Get.context!,
        barrierDismissible: true,
        barrierLabel: AppStrings.close,
        barrierColor: Get.context!.c.scrim,
        transitionDuration: AppDimens.medium,
        transitionBuilder: (_, a, _, w) {
          final v = CurvedAnimation(parent: a, curve: AppDimens.curve);
          return FadeTransition(
              opacity: v, child: ScaleTransition(scale: Tween(begin: 0.94, end: 1.0).animate(v), child: w));
        },
        pageBuilder: (_, _, _) => SafeArea(
          child: Center(
            child: Padding(
              padding: AppDimens.page,
              child: Material(type: MaterialType.transparency, child: Glass(child: child)),
            ),
          ),
        ),
      );

  static Future<T?> sheet<T>({required String title, required Widget child, bool dim = true}) =>
      showModalBottomSheet<T>(
        context: Get.context!,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        barrierColor: dim ? Get.context!.c.scrim : Colors.transparent,
        builder: (context) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: ConstrainedBox(
            constraints:
                BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * AppDimens.sheetMax),
            child: Glass(
              padding: EdgeInsets.zero,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(AppDimens.rSheet)),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: AppDimens.sheetHead,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: AppDimens.grabber,
                              height: AppDimens.grabberHeight,
                              decoration: BoxDecoration(
                                  color: context.c.inkFaint,
                                  borderRadius: BorderRadius.circular(AppDimens.rBar)),
                            ),
                          ),
                          const SizedBox(height: AppDimens.md),
                          Text(title, style: context.t.heading),
                        ],
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(padding: AppDimens.sheetBody, child: child),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  static Future<T?> pick<T>({
    required String title,
    required List<T> options,
    required String Function(T) label,
    IconData Function(T)? icon,
    T? selected,
  }) =>
      sheet<T>(
        title: title,
        child: Builder(
          builder: (context) => Column(children: [
            for (final o in options)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pop(context, o),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppDimens.touch),
                  child: Row(children: [
                    if (icon != null) ...[
                      Icon(icon(o), size: AppDimens.iconMd, color: context.c.primary),
                      const SizedBox(width: AppDimens.md),
                    ],
                    Expanded(child: Text(label(o), style: context.t.strong)),
                    if (o == selected)
                      Icon(Icons.check_rounded,
                          size: AppDimens.iconMd, color: context.c.primary),
                  ]),
                ),
              ),
          ]),
        ),
      );

  static Future<DateTime?> date({
    required String title,
    required DateTime initial,
    required DateTime first,
    required DateTime last,
  }) {
    DateTime clamp(DateTime d) => d.isBefore(first)
        ? first
        : d.isAfter(last)
            ? last
            : d;
    DateTime local(DateTime d) => DateTime(d.year, d.month, d.day);
    var value = local(clamp(initial));
    return sheet<DateTime>(
      title: title,
      child: Builder(
        builder: (context) => Column(children: [
          CalendarDatePicker(
            initialDate: value,
            firstDate: local(first),
            lastDate: local(last),
            onDateChanged: (d) => value = d,
          ),
          AppButton(
              label: AppStrings.useDate,
              onTap: () => Navigator.pop(
                  context, DateTime.utc(value.year, value.month, value.day))),
        ]),
      ),
    );
  }
}

class _Toast extends StatefulWidget {
  const _Toast({required this.text, required this.tone, required this.onDone});
  final String text;
  final ToastTone tone;
  final VoidCallback onDone;
  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: AppDimens.medium)..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(AppConstants.toastDuration, () async {
      if (!mounted) return;
      await _a.reverse();
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (icon, color) = switch (widget.tone) {
      ToastTone.good => (Icons.check_circle_rounded, c.paid),
      ToastTone.bad => (Icons.error_rounded, c.overdue),
      ToastTone.info => (Icons.info_rounded, c.upcoming),
    };
    final v = CurvedAnimation(parent: _a, curve: AppDimens.curve);
    return Positioned(
      top: MediaQuery.paddingOf(context).top + AppDimens.xs,
      left: AppDimens.lg,
      right: AppDimens.lg,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: v,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, -0.5), end: Offset.zero).animate(v),
            child: Material(
              type: MaterialType.transparency,
              child: Semantics(
                liveRegion: true,
                child: Glass(
                  padding: AppDimens.cardTight,
                  child: Row(children: [
                    Icon(icon, color: color, size: AppDimens.iconMd),
                    const SizedBox(width: AppDimens.sm),
                    Expanded(child: Text(widget.text, style: context.t.strong)),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
