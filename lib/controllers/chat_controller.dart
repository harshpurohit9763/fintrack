import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../core/constants/app_strings.dart';
import '../core/widgets/overlays.dart';
import '../services/ai_service.dart';
import '../services/platform_service.dart';
import 'settings_controller.dart';

enum AiState { checking, unsupported, missing, copying, idle, loading, answering }

class ChatMessage {
  const ChatMessage(this.text, {this.mine = false, this.failed = false});
  final String text;
  final bool mine;
  final bool failed;
}

/// Chats live in memory only and are gone when the app closes.
class ChatController extends GetxController with WidgetsBindingObserver {
  ChatController(this.ai, this.platform, this.settings);
  final AiService ai;
  final PlatformService platform;
  final SettingsController settings;

  final state = AiState.checking.obs;
  final progress = 0.0.obs;
  final messages = <ChatMessage>[].obs;
  final partial = ''.obs;
  final input = TextEditingController();
  final scroll = ScrollController();
  bool _stopped = false;

  bool get busy => state.value == AiState.loading || state.value == AiState.answering;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    check();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    input.dispose();
    scroll.dispose();
    ai.unload();
    super.onClose();
  }

  /// The model needs a lot of memory, so it is let go in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused && !busy && ai.loaded) ai.unload();
    if (s == AppLifecycleState.resumed && state.value == AiState.missing) check();
  }

  Future<void> check() async {
    if (!await platform.supportsAi()) {
      state.value = AiState.unsupported;
    } else {
      state.value = await platform.modelPath() == null ? AiState.missing : AiState.idle;
    }
  }

  Future<void> importModel() async {
    progress.value = 0;
    state.value = AiState.copying;
    try {
      if (await settings.outside(() => platform.importModel((p) => progress.value = p))) {
        AppOverlay.toast(AppStrings.modelAdded);
      }
    } catch (_) {
      AppOverlay.toast(AppStrings.modelFailed, tone: ToastTone.bad);
    }
    await check();
  }

  Future<void> removeModel() async {
    if (!await AppOverlay.confirm(
        title: AppStrings.removeModel,
        body: AppStrings.removeModelBody,
        action: AppStrings.remove,
        danger: true)) {
      return;
    }
    await ai.unload();
    await platform.deleteModel();
    await check();
  }

  Future<void> send([String? preset]) async {
    final text = (preset ?? input.text).trim();
    if (text.isEmpty || state.value != AiState.idle) return;
    input.clear();
    messages.add(ChatMessage(text, mine: true));
    partial.value = '';
    _stopped = false;
    _toEnd();
    try {
      if (!ai.loaded) {
        state.value = AiState.loading;
        final path = await platform.modelPath();
        if (path == null) {
          await check();
          return;
        }
        await ai.load(path);
      }
      state.value = AiState.answering;
      await for (final t in ai.ask(text)) {
        partial.value += t;
        _toEnd();
        if (_stopped) break;
      }
      final reply = partial.value.trim();
      messages.add(ChatMessage(reply.isEmpty ? AppStrings.noAnswer : reply));
    } catch (e) {
      debugPrint('Chat failed: $e');
      messages.add(const ChatMessage(AppStrings.chatFailed, failed: true));
      await ai.unload();
    } finally {
      partial.value = '';
      if (busy) state.value = AiState.idle;
      _toEnd();
    }
  }

  Future<void> stop() async {
    _stopped = true;
    await ai.stop();
  }

  Future<void> clear() async {
    messages.clear();
    await ai.resetChat();
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
      });
}
