import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/money_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';
import '../data/database.dart';
import '../domain/enums.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    return Obx(() {
      final all = store.categoriesOf(EntryKind.expense);
      final mine = all.where((c) => !c.locked).toList();
      return AppPage(
        title: AppStrings.categories,
        bottom: AppButton(
            label: AppStrings.addCategory,
            icon: Icons.add_rounded,
            onTap: () => AppOverlay.sheet(
                title: AppStrings.addCategory, child: const _CategoryEditor())),
        children: [
          Text(AppStrings.yours, style: context.t.heading),
          const SizedBox(height: AppDimens.sm),
          mine.isEmpty
              ? Text(AppStrings.noneYet, style: context.t.body)
              : _list(context, mine),
          const SectionTitle(AppStrings.defaults),
          _list(context, all.where((c) => c.locked).toList()),
        ],
      );
    });
  }

  Widget _list(BuildContext context, List<Category> items) => Neu(
        child: Column(children: [
          for (final c in items)
            ListRow(
              icon: AppIcons.named(c.icon),
              title: c.name,
              subtitle: c.budget == null
                  ? AppStrings.noBudget
                  : '${AppStrings.budget} ${Fmt.money(c.budget!)}',
              trailing: Icon(c.locked ? Icons.lock_outline_rounded : Icons.edit_rounded,
                  size: AppDimens.iconSm, color: context.c.inkFaint),
              onTap: () => AppOverlay.sheet(
                  title: c.locked ? c.name : AppStrings.editCategory, child: _CategoryEditor(c)),
            ),
        ]),
      );
}

class _CategoryEditor extends StatefulWidget {
  const _CategoryEditor([this.category]);
  final Category? category;
  @override
  State<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends State<_CategoryEditor> {
  final _m = Get.find<MoneyController>();
  late final _name = TextEditingController(text: widget.category?.name);
  late final _budget = TextEditingController(text: Fmt.input(widget.category?.budget));
  late String _icon = widget.category?.icon ?? AppIcons.choices.first;
  String? _error;

  bool get _locked => widget.category?.locked ?? false;

  @override
  void dispose() {
    _name.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_locked) {
      final error = await _m.saveCategory(widget.category, _name.text, _icon);
      if (error != null) {
        setState(() => _error = error);
        return;
      }
    }
    if (widget.category != null) {
      await _m.setBudget(widget.category!, Fmt.parseMoney(_budget.text));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!_locked) ...[
          AppField(label: AppStrings.categoryName, controller: _name,
              error: _error,
              onChanged: (_) => setState(() => _error = null)),
          FieldShell(
            label: AppStrings.icon,
            child: Wrap(spacing: AppDimens.sm, runSpacing: AppDimens.sm, children: [
              for (final i in AppIcons.choices)
                Neu(
                  radius: AppDimens.rChip,
                  padding: const EdgeInsets.all(AppDimens.sm),
                  color: i == _icon ? context.c.primary : null,
                  semanticLabel: i,
                  onTap: () => setState(() => _icon = i),
                  child: Icon(AppIcons.named(i),
                      size: AppDimens.iconMd,
                      color: i == _icon ? context.c.onPrimary : context.c.ink),
                ),
            ]),
          ),
        ],
        if (widget.category != null)
          AppField(
              label: AppStrings.budget,
              controller: _budget,
              money: true,
              hint: AppStrings.budgetHint),
        AppButton(label: AppStrings.save, onTap: _save),
        if (widget.category != null && !_locked) ...[
          const SizedBox(height: AppDimens.md),
          AppButton(
              label: AppStrings.delete,
              kind: ButtonKind.soft,
              onTap: () {
                Navigator.pop(context);
                _m.deleteCategory(widget.category!);
              }),
        ],
      ]);
}
