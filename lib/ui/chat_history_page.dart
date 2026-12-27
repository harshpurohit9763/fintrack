import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';

class ChatHistoryPage extends StatelessWidget {
  const ChatHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final chat = Get.find<ChatController>();
    return Obx(() => AppPage(
          title: AppStrings.chatHistory,
          actions: [
            AppIconButton(
                icon: Icons.add_comment_rounded,
                label: AppStrings.newChat,
                primary: true,
                onTap: () {
                  chat.newChat();
                  Get.back();
                }),
          ],
          children: [
            if (chat.threads.isEmpty)
              const EmptyState(
                  icon: Icons.forum_rounded,
                  title: AppStrings.noChats,
                  body: AppStrings.noChatsBody)
            else
              Neu(
                child: Column(children: [
                  for (final t in chat.threads)
                    ListRow(
                      icon: Icons.chat_bubble_rounded,
                      title: t.title,
                      subtitle: Fmt.day(DateTime.fromMillisecondsSinceEpoch(t.at)),
                      trailing: AppIconButton(
                          icon: Icons.delete_outline_rounded,
                          label: AppStrings.delete,
                          onTap: () => chat.deleteThread(t)),
                      onTap: () {
                        chat.openThread(t.id);
                        Get.back();
                      },
                    ),
                ]),
              ),
          ],
        ));
  }
}
