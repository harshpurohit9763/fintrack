import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/enums.dart';
import '../constants/app_strings.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import 'controls.dart';
import 'surfaces.dart';

/// Pushed screen: background, back button, title, scrolling body.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.bottom,
  });
  final String title;
  final List<Widget> children;
  final List<Widget> actions;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AppBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.lg,
                AppDimens.sm,
                AppDimens.lg,
                AppDimens.sm,
              ),
              child: Row(
                children: [
                  AppIconButton(
                    icon: Icons.arrow_back_rounded,
                    label: AppStrings.back,
                    onTap: () => Navigator.maybePop(context),
                  ),
                  const SizedBox(width: AppDimens.md),
                  Expanded(
                    child: Text(
                      title,
                      style: context.t.heading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  for (final a in actions) ...[const SizedBox(width: AppDimens.sm), a],
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  AppDimens.lg,
                  AppDimens.sm,
                  AppDimens.lg,
                  AppDimens.xl + MediaQuery.paddingOf(context).bottom,
                ),
                children: children,
              ),
            ),
            if (bottom != null)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.lg,
                    AppDimens.sm,
                    AppDimens.lg,
                    AppDimens.md,
                  ),
                  child: bottom,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Tab screen: large title with actions, room for the nav bar below.
class TabPage extends StatelessWidget {
  const TabPage({super.key, required this.title, required this.children, this.actions = const []});
  final String title;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.lg,
        AppDimens.md,
        AppDimens.lg,
        AppDimens.navClearance,
      ),
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: context.t.title)),
            for (final a in actions) ...[const SizedBox(width: AppDimens.sm), a],
          ],
        ),
        const SizedBox(height: AppDimens.lg),
        ...children,
      ],
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppDimens.xl, bottom: AppDimens.sm),
    child: Row(
      children: [
        Expanded(child: Text(text, style: context.t.heading)),
        if (action != null) SectionLink(action!, onTap: onAction),
      ],
    ),
  );
}

/// A quiet text button.
class SectionLink extends StatelessWidget {
  const SectionLink(this.text, {super.key, this.onTap});
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppDimens.touch),
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.xs),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: context.t.label.copyWith(color: context.c.primary),
          ),
        ),
      ),
    ),
  );
}

class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.color});
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppDimens.iconBox,
    child: Inset(
      radius: AppDimens.rChip,
      child: Icon(icon, size: AppDimens.iconMd, color: color ?? context.c.primary),
    ),
  );
}

class Tag extends StatelessWidget {
  const Tag(this.text, this.color, {super.key, this.icon});
  final String text;
  final Color color;
  final IconData? icon;

  factory Tag.status(BuildContext context, EmiStatus s) =>
      Tag(AppStrings.status(s), context.c.status(s), icon: AppIcons.status(s));

  @override
  Widget build(BuildContext context) => Container(
    padding: AppDimens.badge,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.13),
      borderRadius: BorderRadius.circular(AppDimens.rBar),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AppDimens.tLabel, color: color),
          const SizedBox(width: AppDimens.xxs),
        ],
        Text(
          text,
          style: context.t.caption.copyWith(color: color, fontWeight: FontWeight.w500),
        ),
      ],
    ),
  );
}

/// An amount coloured by its direction: green in, red out.
class MoneyText extends StatelessWidget {
  const MoneyText(this.text, this.kind, {super.key});
  final String text;
  final EntryKind kind;

  @override
  Widget build(BuildContext context) => Text(text,
      style: context.t.amount
          .copyWith(color: kind == EntryKind.income ? context.c.income : context.c.spend));
}

/// Who lent it and at what rate, each in its own colour.
class LenderLine extends StatelessWidget {
  const LenderLine(this.lender, this.rate, {super.key});
  final String lender, rate;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppDimens.xxs),
        child: Wrap(
          spacing: AppDimens.xs,
          runSpacing: AppDimens.xxs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(lender,
                style: context.t.label
                    .copyWith(color: context.c.upcoming, fontWeight: FontWeight.w700)),
            Tag('${AppStrings.roi} $rate', context.c.newEmi),
          ],
        ),
      );
}

/// Label on the left, value on the right.
class Fact extends StatelessWidget {
  const Fact(this.label, this.value, {super.key, this.color, this.strong = false});
  final String label, value;
  final Color? color;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppDimens.xxs + 1),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: AppDimens.sm,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Text(label, style: context.t.body.copyWith(color: context.c.inkSoft)),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: (strong ? context.t.amount : context.t.strong).copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}

class AppProgress extends StatelessWidget {
  const AppProgress(this.value, {super.key, this.color});
  final double value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    value: '${(value * 100).round()}%',
    child: SizedBox(
      height: AppDimens.progress,
      child: Inset(
        radius: AppDimens.rBar,
        padding: const EdgeInsets.all(2),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: value.clamp(0.0, 1.0),
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color ?? context.c.primary,
                borderRadius: BorderRadius.circular(AppDimens.rBar),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class FlowPart {
  const FlowPart(this.label, this.value, this.color, this.text);
  final String label, text;
  final int value;
  final Color color;
}

/// Where the month's money went, as one bar with a legend.
class FlowBar extends StatelessWidget {
  const FlowBar(this.parts, {super.key});
  final List<FlowPart> parts;

  @override
  Widget build(BuildContext context) {
    final live = parts.where((p) => p.value > 0).toList();
    final total = live.fold<int>(0, (s, p) => s + p.value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppDimens.rBar),
          child: SizedBox(
            height: AppDimens.flowBar,
            child: total == 0
                ? const Inset(radius: AppDimens.rBar, child: SizedBox.expand())
                : Row(
                    children: [
                      for (final (i, p) in live.indexed) ...[
                        if (i > 0) const SizedBox(width: 2),
                        Expanded(
                          flex: math.max(1, p.value * 1000 ~/ total),
                          child: ColoredBox(color: p.color, child: const SizedBox.expand()),
                        ),
                      ],
                    ],
                  ),
          ),
        ),
        const SizedBox(height: AppDimens.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final p in parts)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Dot(p.color),
                        const SizedBox(width: AppDimens.xxs + 2),
                        Flexible(child: Text(p.label, style: context.t.caption)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(p.text, style: context.t.amount),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class Dot extends StatelessWidget {
  const Dot(this.color, {super.key});
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: AppDimens.legendDot,
    height: AppDimens.legendDot,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.onAction,
  });
  final IconData icon;
  final String title, body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Neu(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: AppDimens.emptyIcon,
          child: Inset(
            radius: AppDimens.rCard,
            child: Icon(icon, size: AppDimens.iconLg, color: context.c.primary),
          ),
        ),
        const SizedBox(height: AppDimens.md),
        Text(title, style: context.t.heading, textAlign: TextAlign.center),
        const SizedBox(height: AppDimens.xxs),
        Text(
          body,
          style: context.t.body.copyWith(color: context.c.inkSoft),
          textAlign: TextAlign.center,
        ),
        if (action != null) ...[
          const SizedBox(height: AppDimens.lg),
          AppButton(label: action!, onTap: onAction, icon: Icons.add_rounded),
        ],
      ],
    ),
  );
}

class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.selected,
    this.color,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap, onLongPress;

  /// Null where nothing is being selected.
  final bool? selected;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: onTap != null,
    selected: selected,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.xs),
        child: Row(
          children: [
            IconBadge(icon, color: color),
            const SizedBox(width: AppDimens.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.t.strong),
                  if (subtitle != null && subtitle!.isNotEmpty)
                    Text(subtitle!, style: context.t.caption),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppDimens.xs),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * AppDimens.trailingMax,
                ),
                child: FittedBox(fit: BoxFit.scaleDown, child: trailing),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
