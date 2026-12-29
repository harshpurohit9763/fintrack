import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/iou_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';
import '../domain/enums.dart';
import '../domain/form_draft.dart';
import 'form_parts.dart';

class IouPage extends StatelessWidget {
  const IouPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    return Obx(() {
      store.version.value;
      final open = store.ious.where((i) => !i.settled).toList();
      final done = store.ious.where((i) => i.settled).toList();
      return AppPage(
        title: AppStrings.ious,
        actions: [
          AppIconButton(
              icon: Icons.add_rounded,
              label: AppStrings.addIou,
              primary: true,
              onTap: () => openIouForm()),
        ],
        children: [
          if (store.ious.isEmpty)
            EmptyState(
                icon: Icons.handshake_rounded,
                title: AppStrings.noIous,
                body: AppStrings.noIousBody,
                action: AppStrings.addIou,
                onAction: () => openIouForm())
          else
            Glass(
              child: Column(children: [
                Fact(AppStrings.owedToYou, Fmt.money(store.lentOut),
                    color: context.c.income, strong: true),
                Fact(AppStrings.youOwe, Fmt.money(store.borrowed),
                    color: context.c.spend, strong: true),
              ]),
            ),
          const SizedBox(height: AppDimens.lg),
          if (open.isNotEmpty) _IouList(open),
          if (done.isNotEmpty) ...[
            const SectionTitle(AppStrings.settled),
            _IouList(done),
          ],
        ],
      );
    });
  }
}

class _IouList extends StatelessWidget {
  const _IouList(this.items);
  final List<IouView> items;

  @override
  Widget build(BuildContext context) => Neu(
        child: Column(children: [
          for (final v in items)
            ListRow(
              icon: v.iou.kind == IouKind.lent
                  ? Icons.north_east_rounded
                  : Icons.south_west_rounded,
              color: v.iou.kind == IouKind.lent ? context.c.income : context.c.spend,
              title: v.iou.person,
              subtitle: [
                AppStrings.iouKind(v.iou.kind),
                if (!v.settled && v.iou.dueOn != null)
                  AppStrings.dueOn(Fmt.dayShort(v.iou.dueOn!))
                else
                  Fmt.dayShort(v.iou.date),
                if (v.iou.note.isNotEmpty) v.iou.note,
              ].join(', '),
              trailing: Text(Fmt.exact(v.settled ? v.iou.amount : v.left),
                  style: context.t.amount),
              onTap: () => openIou(v.iou.id),
            ),
        ]),
      );
}

Future<void> openIou(int id) {
  final store = Get.find<FinanceStore>(), c = Get.find<IouController>();
  return AppOverlay.sheet(
    title: store.iou(id)?.iou.person ?? '',
    child: Obx(() {
      store.version.value;
      final v = store.iou(id);
      if (v == null) return const SizedBox.shrink();
      final lent = v.iou.kind == IouKind.lent;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Fact(AppStrings.iouKind(v.iou.kind), Fmt.exact(v.iou.amount)),
        Fact(AppStrings.date, Fmt.day(v.iou.date)),
        if (v.iou.dueOn != null)
          Fact(lent ? AppStrings.expectedBy : AppStrings.repayBy, Fmt.day(v.iou.dueOn!)),
        if (v.iou.note.isNotEmpty) Fact(AppStrings.note, v.iou.note),
        Fact(AppStrings.leftToSettle, Fmt.exact(v.left), strong: true),
        for (final p in v.payments)
          ListRow(
            icon: Icons.check_rounded,
            title: Fmt.exact(p.amount),
            subtitle: Fmt.day(p.date),
            trailing: AppIconButton(
                icon: Icons.delete_outline_rounded,
                label: AppStrings.delete,
                onTap: () => c.deletePayment(p)),
          ),
        const SizedBox(height: AppDimens.lg),
        if (!v.settled) ...[
          AppButton(
              label: lent ? AppStrings.gotBack : AppStrings.paidBack,
              icon: Icons.check_rounded,
              onTap: () => openAmountSheet(
                    title: lent ? AppStrings.gotBack : AppStrings.paidBack,
                    initial: v.left,
                    max: v.left,
                    on: store.now,
                    first: v.iou.date,
                    last: store.now,
                    onSave: (a, d, _) => c.pay(v, a, d),
                  )),
          const SizedBox(height: AppDimens.md),
        ],
        AppButton(
            label: AppStrings.editIou, kind: ButtonKind.soft, onTap: () => openIouForm(v)),
      ]);
    }),
  );
}

Future<void> openIouForm([IouView? editing, FormDraft? draft, VoidCallback? onSaved]) => AppOverlay.sheet(
      title: editing == null ? AppStrings.ious : AppStrings.editIou,
      child: GetBuilder<IouForm>(
        init: IouForm(Get.find(), editing, draft),
        global: false,
        builder: (f) => Obx(() {
          final e = f.errors, now = f.store.now;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AppSegmented<IouKind>(
                options: IouKind.values,
                value: f.kind.value,
                text: AppStrings.iouKind,
                onChanged: (k) => f.kind.value = k),
            const SizedBox(height: AppDimens.md),
            AppField(label: AppStrings.person, controller: f.person, error: e['person']),
            AppField(
                label: AppStrings.amount, controller: f.amount, money: true, error: e['amount']),
            AppDateField(
                label: AppStrings.date,
                value: f.date.value,
                first: addMonths(now, -AppConstants.maxTenureMonths),
                last: now,
                onChanged: (d) => f.date.value = d),
            AppDateField(
                label: f.kind.value == IouKind.lent ? AppStrings.expectedBy : AppStrings.repayBy,
                value: f.dueOn.value,
                hint: AppStrings.optional,
                error: e['due'],
                first: f.date.value!,
                last: addMonths(now, AppConstants.maxTenureMonths),
                onChanged: (d) => f.dueOn.value = d),
            if (f.dueOn.value != null) ...[
              AppButton(
                  label: AppStrings.removeDate,
                  kind: ButtonKind.soft,
                  onTap: () => f.dueOn.value = null),
              const SizedBox(height: AppDimens.md),
            ],
            AppField(label: AppStrings.note, controller: f.note, hint: AppStrings.optional),
            FormButtons(
                save: f.save,
                onSaved: onSaved,
                delete: editing == null
                    ? null
                    : () async {
                        final gone = await Get.find<IouController>().delete(editing.iou);
                        // Closes the details sheet underneath as well.
                        if (gone) Get.back();
                        return gone;
                      }),
          ]);
        }),
      ),
    );
