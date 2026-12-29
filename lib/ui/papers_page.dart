import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdfrx/pdfrx.dart';

import '../controllers/finance_store.dart';
import '../controllers/paper_controller.dart';
import '../controllers/settings_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';
import '../domain/enums.dart';
import '../domain/pro_feature.dart';
import 'form_parts.dart';
import 'pro_page.dart';

/// The way in to the papers from other pages.
class PapersRow extends StatelessWidget {
  const PapersRow(this.papers, {super.key, required this.onTap});
  final List<PaperView> papers;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListRow(
      icon: Icons.folder_rounded,
      title: AppStrings.papers,
      subtitle: papers.isEmpty ? AppStrings.papersHint : null,
      trailing: papers.isEmpty ? null : Text('${papers.length}', style: context.t.amount),
      onTap: onTap);
}

class PapersPage extends StatelessWidget {
  const PapersPage({super.key, this.loanId, this.assetId});
  final int? loanId, assetId;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    void add() => openPaperForm(loanId: loanId, assetId: assetId);
    return Obx(() {
      store.version.value;
      final all = store.papers
          .where((p) =>
              (loanId == null || p.paper.loanId == loanId) &&
              (assetId == null || p.paper.assetId == assetId))
          .toList();
      return AppPage(
        title: AppStrings.papers,
        actions: [
          AppIconButton(
              icon: Icons.add_rounded, label: AppStrings.addPaper, primary: true, onTap: add),
        ],
        children: [
          if (all.isEmpty)
            EmptyState(
                icon: Icons.folder_rounded,
                title: AppStrings.noPapers,
                body: AppStrings.noPapersBody,
                action: AppStrings.addPaper,
                onAction: add)
          else ...[
            Neu(
              child: Column(children: [
                for (final p in all)
                  ListRow(
                    icon: AppIcons.paper(p.paper.kind),
                    title: p.paper.name,
                    subtitle: [
                      AppStrings.paperKind(p.paper.kind),
                      AppStrings.pagesCount(p.pages.length),
                      if (p.paper.expiresOn case final d?) AppStrings.validUntil(Fmt.day(d)),
                    ].join(', '),
                    trailing: p.paper.expiresOn?.isBefore(store.now) ?? false
                        ? Tag(AppStrings.expired, context.c.overdue)
                        : null,
                    onTap: () => Get.to(() => PaperPage(p.paper.id)),
                  ),
              ]),
            ),
            const SizedBox(height: AppDimens.lg),
            FutureBuilder(
              future: store.repo.paperBytesTotal(),
              builder: (context, s) => Text(
                  AppStrings.papersSize(((s.data ?? 0) / 1e6).toStringAsFixed(1)),
                  style: context.t.caption),
            ),
          ],
        ],
      );
    });
  }
}

/// One paper, with every page to read, zoom and save.
class PaperPage extends StatelessWidget {
  const PaperPage(this.id, {super.key});
  final int id;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    return Obx(() {
      store.version.value;
      final v = store.paper(id);
      if (v == null) return const AppPage(title: '', children: []);
      final p = v.paper;
      final owner = p.loanId != null
          ? store.loan(p.loanId!)?.loan.name
          : store.asset(p.assetId)?.name;
      return AppPage(
        title: p.name,
        actions: [
          AppIconButton(
              icon: Icons.edit_rounded,
              label: AppStrings.editPaper,
              onTap: () => openPaperForm(editing: v)),
        ],
        children: [
          Neu(
            child: Column(children: [
              Fact(AppStrings.paperType, AppStrings.paperKind(p.kind)),
              if (owner != null) Fact(AppStrings.paperFor, owner),
              if (p.expiresOn case final d?)
                Fact(AppStrings.paperExpires, Fmt.day(d),
                    color: d.isBefore(store.now) ? context.c.overdue : null),
              if (p.note.isNotEmpty) Fact(AppStrings.note, p.note),
            ]),
          ),
          const SizedBox(height: AppDimens.lg),
          for (final (i, page) in v.pages.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: AppDimens.lg),
              child: PageThumb.stored(page.id,
                  pdf: page.pdf,
                  wide: true,
                  onTap: (bytes) => Get.to(() => PageViewer(
                      name: v.pages.length == 1 ? p.name : '${p.name} ${i + 1}',
                      title: AppStrings.pageOf(i + 1, v.pages.length),
                      pdf: page.pdf,
                      bytes: bytes))),
            ),
        ],
      );
    });
  }
}

/// A page in small. Stored ones are read from the database once shown.
class PageThumb extends StatefulWidget {
  const PageThumb.stored(this.id, {super.key, required this.pdf, this.wide = false, this.onTap})
      : bytes = null;
  const PageThumb.fresh(this.bytes, {super.key, required this.pdf})
      : id = null,
        wide = false,
        onTap = null;
  final int? id;
  final Uint8List? bytes;
  final bool pdf, wide;
  final ValueChanged<Uint8List>? onTap;
  @override
  State<PageThumb> createState() => _PageThumbState();
}

class _PageThumbState extends State<PageThumb> {
  late final _bytes = widget.bytes != null
      ? Future.value(widget.bytes)
      : Get.find<FinanceStore>().repo.paperBytes(widget.id!);

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: _bytes,
        builder: (context, s) {
          final bytes = s.data;
          return GestureDetector(
            onTap: bytes == null || widget.onTap == null ? null : () => widget.onTap!(bytes),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppDimens.rField),
              child: SizedBox(
                width: widget.wide ? double.infinity : AppDimens.thumb,
                height: widget.wide ? AppDimens.chart : AppDimens.thumb,
                child: bytes == null || widget.pdf
                    ? Inset(
                        child: Center(
                            child: Icon(
                                bytes == null
                                    ? Icons.hourglass_empty_rounded
                                    : Icons.picture_as_pdf_rounded,
                                size: AppDimens.iconLg,
                                color: context.c.primary)))
                    : Image.memory(bytes,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        cacheWidth: widget.wide ? 900 : 260,
                        semanticLabel: AppStrings.pages),
              ),
            ),
          );
        },
      );
}

class PageViewer extends StatelessWidget {
  const PageViewer(
      {super.key,
      required this.name,
      required this.title,
      required this.pdf,
      required this.bytes});
  final String name, title;
  final bool pdf;
  final Uint8List bytes;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.transparent,
        body: AppBackground(
          child: SafeArea(
            child: Column(children: [
              Padding(
                padding: AppDimens.sheetHead,
                child: Row(children: [
                  AppIconButton(
                      icon: Icons.arrow_back_rounded, label: AppStrings.back, onTap: Get.back),
                  const SizedBox(width: AppDimens.sm),
                  Expanded(child: Text(title, style: context.t.heading)),
                  AppIconButton(
                      icon: Icons.download_rounded,
                      label: AppStrings.saveCopy,
                      onTap: () => Get.find<SettingsController>()
                          .savePage(name, pdf: pdf, bytes: bytes)),
                ]),
              ),
              Expanded(
                child: pdf
                    ? PdfViewer.data(bytes,
                        sourceName: name,
                        params: const PdfViewerParams(backgroundColor: Colors.transparent))
                    : InteractiveViewer(
                        maxScale: 6,
                        child: Center(child: Image.memory(bytes, semanticLabel: name))),
              ),
            ]),
          ),
        ),
      );
}

Future<void> openPaperForm({PaperView? editing, int? loanId, int? assetId}) async {
  if (editing == null && !await allowPro(ProFeature.papers)) return;
  await AppOverlay.sheet(
    title: editing == null ? AppStrings.addPaper : AppStrings.editPaper,
    child: GetBuilder<PaperForm>(
      init: PaperForm(Get.find(), editing: editing, loanId: loanId, assetId: assetId),
      global: false,
      builder: (f) => Obx(() {
        final e = f.errors, now = f.store.now;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          FieldShell(
            label: AppStrings.pages,
            error: e['pages'],
            child: SizedBox(
              width: double.infinity,
              child: Wrap(spacing: AppDimens.sm, runSpacing: AppDimens.sm, children: [
                for (final p in f.kept)
                  _Removable(
                      onTap: () => f.removed.add(p.id),
                      child: PageThumb.stored(p.id, key: ValueKey(p.id), pdf: p.pdf)),
                for (final p in f.added)
                  _Removable(
                      onTap: () => f.added.remove(p),
                      child: PageThumb.fresh(p.bytes, key: ObjectKey(p.bytes), pdf: p.pdf)),
              ]),
            ),
          ),
          Row(children: [
            Expanded(
                child: AppButton(
                    label: AppStrings.takePhoto,
                    icon: Icons.photo_camera_rounded,
                    kind: ButtonKind.soft,
                    busy: f.busy.value,
                    onTap: f.photo)),
            const SizedBox(width: AppDimens.md),
            Expanded(
                child: AppButton(
                    label: AppStrings.fromFiles,
                    icon: Icons.attach_file_rounded,
                    kind: ButtonKind.soft,
                    busy: f.busy.value,
                    onTap: f.files)),
          ]),
          const SizedBox(height: AppDimens.lg),
          AppField(
              label: AppStrings.paperName,
              controller: f.name,
              hint: AppStrings.paperNameHint,
              error: e['name']),
          AppSelect<PaperKind>(
              label: AppStrings.paperType,
              value: f.kind.value,
              options: PaperKind.values,
              text: AppStrings.paperKind,
              icon: AppIcons.paper,
              onChanged: (k) => f.kind.value = k),
          if (f.owners.isNotEmpty)
            AppSelect<PaperOwner?>(
                label: AppStrings.paperFor,
                value: f.owner.value,
                empty: AppStrings.nothingLinked,
                hint: AppStrings.optional,
                options: [null, ...f.owners],
                text: (o) => o?.name ?? AppStrings.nothingLinked,
                onChanged: (o) => f.owner.value = o),
          AppDateField(
              label: AppStrings.paperExpires,
              value: f.expires.value,
              hint: AppStrings.optional,
              first: addMonths(now, -AppConstants.maxTenureMonths),
              last: addMonths(now, AppConstants.maxTenureMonths),
              onChanged: (d) => f.expires.value = d),
          if (f.expires.value != null) ...[
            RemindField(
                selected: f.remind.toSet(),
                onToggle: (d) => f.remind.contains(d) ? f.remind.remove(d) : f.remind.add(d)),
            AppButton(
                label: AppStrings.removeDate,
                kind: ButtonKind.soft,
                onTap: () => f.expires.value = null),
            const SizedBox(height: AppDimens.md),
          ],
          AppField(label: AppStrings.note, controller: f.note, hint: AppStrings.optional),
          FormButtons(
              save: f.save,
              delete: editing == null
                  ? null
                  : () async {
                      final gone = await f.delete();
                      // The page showing it goes as well.
                      if (gone) Get.back();
                      return gone;
                    }),
        ]);
      }),
    ),
  );
}

class _Removable extends StatelessWidget {
  const _Removable({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        child,
        AppIconButton(icon: Icons.close_rounded, label: AppStrings.remove, onTap: onTap),
      ]);
}
