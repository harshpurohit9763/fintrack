import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../controllers/finance_store.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/charts.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/rich_reply.dart';
import '../core/widgets/surfaces.dart';
import '../domain/reply.dart';
import 'chat_history_page.dart';
import 'draft_card.dart';
import 'form_card.dart';
import 'home_tab.dart';
import 'shell.dart';

class ChatTab extends StatelessWidget {
  const ChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    final chat = Get.find<ChatController>();
    final store = Get.find<FinanceStore>();
    chat.onForm = (m, i) => openChatForm(chat, m, i);
    return Obx(() {
      store.version.value;
      switch (chat.state.value) {
        case AiState.checking:
          return TabPage(title: AppStrings.chat, children: []);
        case AiState.copying:
          return _setup(context, store, [
            Glass(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(AppStrings.copying, style: context.t.heading),
                Text(AppStrings.copyingBody, style: context.t.caption),
                const SizedBox(height: AppDimens.md),
                AppProgress(chat.progress.value),
              ]),
            ),
          ]);
        case _:
          return _Conversation(chat);
      }
    });
  }

  Widget _setup(BuildContext context, FinanceStore store, List<Widget> top) => TabPage(
        title: AppStrings.chat,
        children: [
          ...top,
          SectionTitle(AppStrings.insights),
          store.insights.isEmpty
              ? Text(AppStrings.noInsights, style: context.t.body)
              : InsightList(store.insights),
        ],
      );
}

class _Conversation extends StatelessWidget {
  const _Conversation(this.chat);
  final ChatController chat;

  @override
  Widget build(BuildContext context) {
    final bottom = NavRoom.of(context)
        ? MediaQuery.paddingOf(context).bottom + AppDimens.nav + AppDimens.xl
        : AppDimens.sm;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.only(top: AppDimens.md, bottom: bottom),
        child: Obx(() {
          chat.store.version.value;
          final open = chat.openDrafts;
          return Column(children: [
            Padding(
              padding: AppDimens.page,
              child: Row(children: [
                Expanded(child: Text(AppStrings.chat, style: context.t.title)),
                if (!chat.busy) ...[
                  if (chat.threads.isNotEmpty)
                    AppIconButton(
                        icon: Icons.history_rounded,
                        label: AppStrings.chatHistory,
                        onTap: () {
                          // Or the keyboard comes back with this page.
                          FocusManager.instance.primaryFocus?.unfocus();
                          Get.to(() => const ChatHistoryPage());
                        }),
                  if (chat.messages.isNotEmpty) ...[
                    const SizedBox(width: AppDimens.sm),
                    AppIconButton(
                        icon: Icons.add_comment_rounded,
                        label: AppStrings.newChat,
                        onTap: chat.newChat),
                  ],
                ],
              ]),
            ),
            const SizedBox(height: AppDimens.sm),
            // Full width and clipped: messages end at the title and the box
            // below, and their shadows are not cut at the sides.
            Expanded(
              child: chat.messages.isEmpty && !chat.busy ? _intro(context) : _list(context),
            ),
            if (open.isNotEmpty && !chat.busy)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppDimens.lg, AppDimens.sm, AppDimens.lg, 0),
                child: Row(children: [
                  Expanded(
                    child: AppButton(
                        label: open.length == 1 ? AppStrings.oneCorrect : AppStrings.allCorrect,
                        icon: Icons.done_all_rounded,
                        onTap: chat.addAll),
                  ),
                  const SizedBox(width: AppDimens.sm),
                  AppChoiceChip(
                      label: AppStrings.discardCards, selected: false, onTap: chat.discardAll),
                ]),
              ),
            const SizedBox(height: AppDimens.sm),
            _box(context),
          ]);
        }),
      ),
    );
  }

  Widget _intro(BuildContext context) => ListView(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.lg, vertical: AppDimens.sm),
        children: [
          Text(AppStrings.chatIntro, style: context.t.heading),
          Text(AppStrings.chatIntroBody,
              style: context.t.body.copyWith(color: context.c.inkSoft)),
          const SizedBox(height: AppDimens.lg),
          for (final p in AppStrings.prompts) _Question(p, chat),
          // Store users have no model file to pick.
          if (chat.state.value == AiState.missing &&
              (chat.delivers.value || !AppConstants.sells)) ...[
            const SizedBox(height: AppDimens.md),
            Neu(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(AppStrings.modelMissing, style: context.t.strong),
                Text(AppStrings.modelMissingBody(chat.size.value, chat.delivers.value),
                    style: context.t.caption),
                const SizedBox(height: AppDimens.sm),
                AppButton(
                    label: chat.delivers.value ? AppStrings.getModel : AppStrings.chooseFile,
                    icon: Icons.memory_rounded,
                    kind: ButtonKind.soft,
                    onTap: chat.delivers.value ? chat.fetchModel : chat.importModel),
              ]),
            ),
          ],
        ],
      );

  Widget _list(BuildContext context) {
    final all = chat.messages.reversed.toList();
    final next = chat.busy ? const <String>[] : all.firstOrNull?.extra.next ?? const [];
    return ListView(
      controller: chat.scroll,
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.lg, vertical: AppDimens.sm),
      children: [
        if (next.isNotEmpty)
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(AppStrings.askNext, style: context.t.label),
            const SizedBox(height: AppDimens.xs),
            for (final q in next) _Question(q, chat),
          ]),
        if (chat.busy)
          _Bubble(
              chat,
              ChatMessage(chat.state.value == AiState.loading
                  ? AppStrings.loadingModel
                  : chat.partial.value.isEmpty
                      ? AppStrings.thinking
                      : chat.partial.value)),
        for (final m in all) _Bubble(chat, m, key: m.id == null ? null : ValueKey(m.id)),
      ],
    );
  }

  Widget _box(BuildContext context) => Padding(
        padding: AppDimens.page,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Inset(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
              child: TextField(
                controller: chat.input,
                minLines: 1,
                maxLines: 4,
                style: context.t.body,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => chat.send(),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: AppStrings.chatHint,
                  hintStyle: context.t.body.copyWith(color: context.c.inkSoft),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppDimens.sm),
          chat.state.value == AiState.answering
              ? AppIconButton(
                  icon: Icons.stop_rounded, label: AppStrings.stop, onTap: chat.stop)
              : AppIconButton(
                  icon: Icons.arrow_upward_rounded,
                  label: AppStrings.send,
                  primary: true,
                  onTap: chat.send),
        ]),
      );
}

/// A question that is sent as it stands when tapped.
class _Question extends StatelessWidget {
  const _Question(this.text, this.chat);
  final String text;
  final ChatController chat;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppDimens.sm),
        child: Neu(
          radius: AppDimens.rField,
          depth: AppDimens.controlDepth,
          padding: AppDimens.field,
          onTap: () => chat.send(text),
          child: Row(children: [
            Expanded(child: Text(text, style: context.t.strong)),
            const SizedBox(width: AppDimens.xs),
            Icon(Icons.north_east_rounded, size: AppDimens.iconSm, color: context.c.primary),
          ]),
        ),
      );
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.chat, this.m, {super.key});
  final ChatController chat;
  final ChatMessage m;

  @override
  Widget build(BuildContext context) {
    final x = m.extra;
    final wide = x.blocks.isNotEmpty;
    final bubble = ConstrainedBox(
      constraints: BoxConstraints(
          maxWidth: wide
              ? double.infinity
              : MediaQuery.sizeOf(context).width * AppDimens.chatBubbleMax),
      child: Neu(
        radius: AppDimens.rField,
        padding: AppDimens.cardTight,
        color: m.mine ? context.c.primary : null,
        child: m.mine || m.failed
            ? Text(m.text,
                style: context.t.body.copyWith(
                    color: m.mine ? context.c.onPrimary : context.c.overdue))
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                RichReply(m.text),
                for (final b in x.blocks) _Block(b),
                if (x.ai && AppConstants.supportEmail.isNotEmpty)
                  Align(
                      alignment: Alignment.centerRight,
                      child: SectionLink(AppStrings.report, onTap: () => chat.report(m))),
              ]),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft, child: bubble),
        for (final (i, d) in x.drafts.indexed) DraftCard(chat, m, i, d),
        for (final (i, f) in x.forms.indexed) FormCard(chat, m, i, f),
      ]),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block(this.b);
  final ReplyBlock b;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppDimens.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(b.title, style: context.t.label.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppDimens.xs),
          switch (b) {
            FactsBlock(:final rows) => Column(children: [
                for (final r in rows)
                  Fact(r.$1, r.$2, color: r.$3 ? context.c.income : null, strong: r.$3)
              ]),
            LinesBlock(:final labels, :final series) => CompareChart(labels, series),
            BarsBlock(:final rows) => AmountBars(rows),
            MonthsBlock(:final rows) => Column(children: [
                InOutChart(rows),
                Row(children: [
                  Dot(context.c.income),
                  const SizedBox(width: AppDimens.xs),
                  Text(AppStrings.inLabel, style: context.t.caption),
                  const SizedBox(width: AppDimens.md),
                  Dot(context.c.spend),
                  const SizedBox(width: AppDimens.xs),
                  Text(AppStrings.outLabel, style: context.t.caption),
                ]),
              ]),
          },
        ]),
      );
}
