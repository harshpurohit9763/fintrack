import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../controllers/finance_store.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';
import 'home_tab.dart';

class ChatTab extends StatelessWidget {
  const ChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    final chat = Get.find<ChatController>();
    final store = Get.find<FinanceStore>();
    return Obx(() {
      store.version.value;
      switch (chat.state.value) {
        case AiState.checking:
          return const TabPage(title: AppStrings.chat, children: []);
        case AiState.unsupported:
          return _setup(context, store, const [
            EmptyState(
                icon: Icons.phonelink_off_rounded,
                title: AppStrings.unsupported,
                body: AppStrings.unsupportedBody),
          ]);
        case AiState.missing:
          return _setup(context, store, [
            EmptyState(
                icon: Icons.memory_rounded,
                title: AppStrings.modelMissing,
                body: AppStrings.modelMissingBody,
                action: AppStrings.chooseFile,
                onAction: chat.importModel),
          ]);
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
        case AiState.idle || AiState.loading || AiState.answering:
          return _Conversation(chat);
      }
    });
  }

  Widget _setup(BuildContext context, FinanceStore store, List<Widget> top) => TabPage(
        title: AppStrings.chat,
        children: [
          ...top,
          const SectionTitle(AppStrings.insights),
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
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            AppDimens.lg,
            AppDimens.md,
            AppDimens.lg,
            keyboard
                ? AppDimens.sm
                : MediaQuery.paddingOf(context).bottom + AppDimens.nav + AppDimens.xl),
        child: Obx(() => Column(children: [
              Row(children: [
                Expanded(child: Text(AppStrings.chat, style: context.t.title)),
                if (chat.messages.isNotEmpty && !chat.busy)
                  AppIconButton(
                      icon: Icons.refresh_rounded,
                      label: AppStrings.clearChat,
                      onTap: chat.clear),
              ]),
              const SizedBox(height: AppDimens.md),
              Expanded(
                child: ListView(
                  controller: chat.scroll,
                  clipBehavior: Clip.none,
                  children: [
                    if (chat.messages.isEmpty) ...[
                      Text(AppStrings.chatIntro, style: context.t.heading),
                      Text(AppStrings.chatIntroBody,
                          style: context.t.body.copyWith(color: context.c.inkSoft)),
                      const SizedBox(height: AppDimens.lg),
                      for (final p in AppStrings.prompts)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppDimens.md),
                          child: Neu(
                              radius: AppDimens.rField,
                              padding: AppDimens.field,
                              onTap: () => chat.send(p),
                              child: Text(p, style: context.t.strong)),
                        ),
                    ],
                    for (final m in chat.messages) _Bubble(m),
                    if (chat.busy)
                      _Bubble(ChatMessage(
                        chat.state.value == AiState.loading
                            ? AppStrings.loadingModel
                            : chat.partial.value.isEmpty
                                ? AppStrings.thinking
                                : chat.partial.value,
                      )),
                  ],
                ),
              ),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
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
            ])),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.m);
  final ChatMessage m;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppDimens.md),
        child: Align(
          alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * AppDimens.chatBubbleMax),
            child: Neu(
              radius: AppDimens.rField,
              padding: AppDimens.cardTight,
              color: m.mine ? context.c.primary : null,
              child: Text(m.text,
                  style: context.t.body.copyWith(
                      color: m.mine
                          ? context.c.onPrimary
                          : m.failed
                              ? context.c.overdue
                              : null)),
            ),
          ),
        ),
      );
}
