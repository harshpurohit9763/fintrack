import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_strings.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../utils/format.dart';
import 'overlays.dart';
import 'surfaces.dart';

enum ButtonKind { primary, soft, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.kind = ButtonKind.primary,
    this.icon,
    this.busy = false,
  });
  final String label;
  final VoidCallback? onTap;
  final ButtonKind kind;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (bg, fg) = switch (kind) {
      ButtonKind.primary => (c.primary, c.onPrimary),
      ButtonKind.soft => (c.surface, c.ink),
      ButtonKind.danger => (c.overdue, c.onPrimary),
    };
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Neu(
        color: bg,
        depth: AppDimens.controlDepth,
        radius: AppDimens.rField,
        padding: AppDimens.field,
        onTap: busy ? null : onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppDimens.button - 2 * AppDimens.sm),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (busy)
              SizedBox.square(
                  dimension: AppDimens.iconSm,
                  child: CircularProgressIndicator(strokeWidth: 2, color: fg))
            else if (icon != null)
              Icon(icon, size: AppDimens.iconSm, color: fg),
            if (busy || icon != null) const SizedBox(width: AppDimens.xs),
            Flexible(
                child: Text(label,
                    textAlign: TextAlign.center, style: context.t.button.copyWith(color: fg))),
          ]),
        ),
      ),
    );
  }
}

class AppIconButton extends StatelessWidget {
  const AppIconButton(
      {super.key, required this.icon, required this.label, required this.onTap, this.primary = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) => Neu(
        padding: EdgeInsets.zero,
        radius: AppDimens.rField,
        color: primary ? context.c.primary : null,
        semanticLabel: label,
        onTap: onTap,
        child: SizedBox.square(
            dimension: AppDimens.touch,
            child: Icon(icon,
                size: AppDimens.iconMd,
                color: primary ? context.c.onPrimary : context.c.ink)),
      );
}

/// Label above, error or hint below, for every kind of input.
class FieldShell extends StatelessWidget {
  const FieldShell({super.key, required this.label, required this.child, this.error, this.hint});
  final String label;
  final Widget child;
  final String? error;
  final String? hint;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppDimens.md),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: context.t.label),
          const SizedBox(height: AppDimens.xs),
          child,
          if (error != null || hint != null)
            Padding(
              padding: const EdgeInsets.only(top: AppDimens.xxs),
              child: Text(error ?? hint!,
                  style: context.t.caption
                      .copyWith(color: error != null ? context.c.overdue : context.c.inkSoft)),
            ),
        ]),
      );
}

class AppField extends StatefulWidget {
  const AppField({
    super.key,
    required this.label,
    required this.controller,
    this.error,
    this.hint,
    this.money = false,
    this.decimal = false,
    this.integer = false,
    this.obscure = false,
    this.suffix,
    this.onChanged,
    this.autofocus = false,
  });
  final String label;
  final TextEditingController controller;
  final String? error, hint, suffix;
  final bool money, decimal, integer, obscure, autofocus;
  final ValueChanged<String>? onChanged;

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final numeric = w.money || w.decimal || w.integer;
    return FieldShell(
      label: w.label,
      error: w.error,
      hint: w.hint,
      child: Inset(
        outline: w.error != null ? context.c.overdue : null,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
        child: Row(children: [
          if (w.money) ...[
            Text(Fmt.sign, style: context.t.amount.copyWith(color: context.c.inkSoft)),
            const SizedBox(width: AppDimens.xs),
          ],
          Expanded(
            child: Semantics(
              label: w.label,
              child: TextField(
                controller: w.controller,
                autofocus: w.autofocus,
                obscureText: _hidden,
                autocorrect: !w.obscure,
                enableSuggestions: !w.obscure,
                onChanged: w.onChanged,
                style: numeric ? context.t.amount : context.t.body,
                keyboardType: numeric
                    ? TextInputType.numberWithOptions(decimal: !w.integer)
                    : w.obscure
                        ? TextInputType.visiblePassword
                        : null,
                textCapitalization:
                    numeric || w.obscure ? TextCapitalization.none : TextCapitalization.sentences,
                inputFormatters: [
                  if (w.money) const MoneyFormatter(),
                  if (w.integer) FilteringTextInputFormatter.digitsOnly,
                  if (w.decimal) FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}\.?\d{0,3}')),
                ],
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: AppDimens.md),
                ),
              ),
            ),
          ),
          if (w.suffix != null) Text(w.suffix!, style: context.t.label),
          if (w.obscure)
            Semantics(
              container: true,
              button: true,
              label: _hidden ? AppStrings.showText : AppStrings.hideText,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _hidden = !_hidden),
                child: SizedBox.square(
                    dimension: AppDimens.touch,
                    child: Icon(_hidden ? AppIcons.show : AppIcons.hide,
                        size: AppDimens.iconMd, color: context.c.inkSoft)),
              ),
            ),
        ]),
      ),
    );
  }
}

/// Groups digits as 25,00,000 while typing.
class MoneyFormatter extends TextInputFormatter {
  const MoneyFormatter();
  static final _allowed = RegExp(r'^\d{0,10}(\.\d{0,2})?$');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue value) {
    final raw = value.text.replaceAll(',', '');
    if (raw.isEmpty) return TextEditingValue.empty;
    if (!_allowed.hasMatch(raw)) return old;
    final parts = raw.split('.');
    final whole = Fmt.input((int.tryParse(parts[0]) ?? 0) * 100);
    final text = parts.length > 1 ? '$whole.${parts[1]}' : whole;
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

class _TapField extends StatelessWidget {
  const _TapField(
      {required this.label, required this.text, required this.icon, required this.onTap, this.error, this.hint});
  final String label, text;
  final IconData icon;
  final Future<void> Function() onTap;
  final String? error, hint;

  @override
  Widget build(BuildContext context) => FieldShell(
        label: label,
        error: error,
        hint: hint,
        child: Semantics(
          container: true,
          button: true,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              FocusManager.instance.primaryFocus?.unfocus();
              await onTap();
              // Closing a sheet hands focus back to the last field; keep the keyboard down.
              WidgetsBinding.instance.addPostFrameCallback(
                  (_) => FocusManager.instance.primaryFocus?.unfocus());
            },
            child: Inset(
              outline: error != null ? context.c.overdue : null,
              padding: AppDimens.field,
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(minHeight: AppDimens.fieldMin - 2 * AppDimens.sm),
                child: Row(children: [
                  Expanded(child: Text(text, style: context.t.body)),
                  Icon(icon, size: AppDimens.iconMd, color: context.c.inkSoft),
                ]),
              ),
            ),
          ),
        ),
      );
}

class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.text,
    required this.onChanged,
    this.icon,
    this.error,
    this.hint,
    this.empty,
  });
  final String label;
  final T? value;
  final List<T> options;
  final String Function(T) text;
  final IconData Function(T)? icon;
  final ValueChanged<T> onChanged;
  final String? error, hint;

  /// Shown while nothing is chosen.
  final String? empty;

  @override
  Widget build(BuildContext context) => _TapField(
        label: label,
        text: value == null ? empty ?? AppStrings.choose : text(value as T),
        icon: Icons.expand_more_rounded,
        error: error,
        hint: hint,
        onTap: () async {
          final v = await AppOverlay.pick<T>(
              title: label, options: options, label: text, icon: icon, selected: value);
          if (v != null) onChanged(v);
        },
      );
}

class AppDateField extends StatelessWidget {
  const AppDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.first,
    required this.last,
    this.error,
    this.hint,
  });
  final String label;
  final DateTime? value;
  final DateTime first, last;
  final ValueChanged<DateTime> onChanged;
  final String? error, hint;

  @override
  Widget build(BuildContext context) => _TapField(
        label: label,
        text: value == null ? AppStrings.chooseDate : Fmt.day(value!),
        icon: Icons.calendar_today_rounded,
        error: error,
        hint: hint,
        onTap: () async {
          final v = await AppOverlay.date(
              title: label, initial: value ?? today(), first: first, last: last);
          if (v != null) onChanged(v);
        },
      );
}

class AppSegmented<T> extends StatelessWidget {
  const AppSegmented(
      {super.key, required this.options, required this.value, required this.text, required this.onChanged});
  final List<T> options;
  final T? value;
  final String Function(T) text;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Inset(
        padding: const EdgeInsets.all(AppDimens.xxs),
        child: Row(children: [
          for (final o in options)
            Expanded(
              child: Semantics(
                button: true,
                selected: o == value,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(o),
                  child: AnimatedContainer(
                    duration: AppDimens.fast,
                    constraints: const BoxConstraints(minHeight: AppDimens.segmented),
                    padding: const EdgeInsets.symmetric(horizontal: AppDimens.xxs),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: o == value ? context.c.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppDimens.rChip),
                    ),
                    child: Text(text(o),
                        textAlign: TextAlign.center,
                        style: context.t.label.copyWith(
                            color: o == value ? context.c.onPrimary : context.c.inkSoft)),
                  ),
                ),
              ),
            ),
        ]),
      );
}

class AppSwitchRow extends StatelessWidget {
  const AppSwitchRow(
      {super.key, required this.label, this.hint, required this.value, required this.onChanged});
  final String label;
  final String? hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Semantics(
          toggled: value,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(!value),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppDimens.touch),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(label, style: context.t.strong),
                    if (hint != null) Text(hint!, style: context.t.caption),
                  ]),
                ),
                const SizedBox(width: AppDimens.sm),
                SizedBox(
                  width: AppDimens.switchWidth,
                  height: AppDimens.switchHeight,
                  child: Inset(
                    radius: AppDimens.switchHeight / 2,
                    padding: const EdgeInsets.all(AppDimens.xxs),
                    child: AnimatedAlign(
                      duration: AppDimens.fast,
                      curve: AppDimens.curve,
                      alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: value ? context.c.primary : context.c.inkFaint),
                        ),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      );
}

class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip(
      {super.key, required this.label, required this.selected, required this.onTap, this.icon});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? context.c.onPrimary : context.c.ink;
    return Semantics(
      selected: selected,
      child: Neu(
        depth: AppDimens.controlDepth,
        radius: AppDimens.rChip,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.md, vertical: AppDimens.sm),
        color: selected ? context.c.primary : null,
        onTap: onTap,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: AppDimens.iconSm, color: fg),
            const SizedBox(width: AppDimens.xs),
          ],
          Text(label, style: context.t.label.copyWith(color: fg)),
        ]),
      ),
    );
  }
}

class AppSlider extends StatelessWidget {
  const AppSlider({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    required this.text,
    required this.onChanged,
  });
  final String label, text;
  final double value, max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return MergeSemantics(
      child: Semantics(
        label: label,
        child: SliderTheme(
          data: SliderThemeData(
            trackHeight: AppDimens.progress,
            activeTrackColor: c.primary,
            inactiveTrackColor: c.inkFaint.withValues(alpha: 0.3),
            thumbColor: c.primary,
            overlayColor: c.primary.withValues(alpha: 0.13),
          ),
          child: Slider(
            value: value.clamp(0, max),
            max: max,
            semanticFormatterCallback: (_) => text,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}
