import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';
import '../data/database.dart';

class ChatHistoryPage extends StatefulWidget {
  const ChatHistoryPage({super.key});
  @override
  State<ChatHistoryPage> createState() => _ChatHistoryPageState();
}

class _ChatHistoryPageState extends State<ChatHistoryPage> {
  final _chat = Get.find<ChatController>();
  bool _selecting = false;
  final _picked = <int>{};

  void _stop() => setState(() {
        _selecting = false;
        _picked.clear();
      });

  void _toggle(int id) => setState(() {
        _selecting = true;
        if (!_picked.remove(id)) _picked.add(id);
      });

  Future<void> _delete() async {
    if (await _chat.deleteThreads({..._picked}) && mounted) _stop();
  }

  @override
  Widget build(BuildContext context) => Obx(() {
        final all = _chat.threads.toList();
        final every = _picked.length == all.length;
        return PopScope(
          canPop: !_selecting,
          onPopInvokedWithResult: (did, _) {
            if (!did) _stop();
          },
          child: AppPage(
            title: _selecting ? AppStrings.selectedCount(_picked.length) : AppStrings.chatHistory,
            actions: [
              if (_selecting)
                AppIconButton(
                    icon: Icons.close_rounded, label: AppStrings.cancel, onTap: _stop)
              else ...[
                if (all.isNotEmpty)
                  AppIconButton(
                      icon: Icons.checklist_rounded,
                      label: AppStrings.selectChats,
                      onTap: () => setState(() => _selecting = true)),
                AppIconButton(
                    icon: Icons.add_comment_rounded,
                    label: AppStrings.newChat,
                    primary: true,
                    onTap: () {
                      _chat.newChat();
                      Get.back();
                    }),
              ],
            ],
            bottom: !_selecting
                ? null
                : AppButton(
                    label: AppStrings.deleteCount(_picked.length),
                    icon: Icons.delete_outline_rounded,
                    kind: ButtonKind.danger,
                    onTap: _picked.isEmpty ? null : _delete),
            children: [
              if (all.isEmpty)
                const EmptyState(
                    icon: Icons.forum_rounded,
                    title: AppStrings.noChats,
                    body: AppStrings.noChatsBody)
              else ...[
                if (_selecting) ...[
                  AppChoiceChip(
                      label: every ? AppStrings.selectNone : AppStrings.selectAll,
                      icon: every ? Icons.remove_done_rounded : Icons.done_all_rounded,
                      selected: every,
                      onTap: () => setState(
                          () => every ? _picked.clear() : _picked.addAll(all.map((t) => t.id)))),
                  const SizedBox(height: AppDimens.md),
                ],
                Neu(child: Column(children: [for (final t in all) _row(t)])),
              ],
            ],
          ),
        );
      });

  Widget _row(ChatThread t) {
    final on = _picked.contains(t.id);
    return ListRow(
      icon: Icons.chat_bubble_rounded,
      title: t.title,
      subtitle: Fmt.day(DateTime.fromMillisecondsSinceEpoch(t.at)),
      selected: _selecting ? on : null,
      onLongPress: () => _toggle(t.id),
      onTap: () {
        if (_selecting) return _toggle(t.id);
        _chat.openThread(t.id);
        Get.back();
      },
      trailing: _selecting
          ? SizedBox.square(
              dimension: AppDimens.touch,
              child: Icon(
                  on ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  color: on ? context.c.primary : context.c.inkFaint))
          : AppIconButton(
              icon: Icons.delete_outline_rounded,
              label: AppStrings.delete,
              onTap: () => _chat.deleteThreads({t.id})),
    );
  }
}
