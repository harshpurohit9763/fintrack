import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' hide Value;

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../data/repository.dart';
import '../domain/entry_draft.dart';
import '../domain/entry_words.dart';
import '../domain/enums.dart';
import '../domain/reply.dart';
import '../services/ai_service.dart';
import '../services/entry_parser.dart';
import '../services/finance_tools.dart';
import '../services/platform_service.dart';
import 'finance_store.dart';
import 'settings_controller.dart';

enum AiState { checking, unsupported, missing, copying, idle, loading, answering }

class ChatMessage {
  const ChatMessage(this.text,
      {this.id, this.mine = false, this.failed = false, this.extra = const ReplyExtra()});

  /// Null for what is not kept: a failure, or a reply still being written.
  final int? id;
  final String text;
  final bool mine;
  final bool failed;
  final ReplyExtra extra;
}

/// Chats are kept in the app's encrypted database and nowhere else.
class ChatController extends GetxController with WidgetsBindingObserver {
  ChatController(this.ai, this.platform, this.settings);
  final AiService ai;
  final PlatformService platform;
  final SettingsController settings;

  final state = AiState.checking.obs;
  final progress = 0.0.obs;
  final messages = <ChatMessage>[].obs;
  final threads = <ChatThread>[].obs;
  final partial = ''.obs;
  final modelFile = AppConstants.modelFile.obs;
  final input = TextEditingController();
  final scroll = ScrollController();
  int? _thread;
  bool _stopped = false, _chosen = false, _saving = false;
  StreamSubscription? _sub;

  FinanceStore get store => ai.tools.store;
  EntryParser get parser => ai.tools.parser;
  Repository get _repo => store.repo;
  bool get busy => state.value == AiState.loading || state.value == AiState.answering;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _sub = _repo.chats().listen(_onThreads);
    check();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _sub?.cancel();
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
      modelFile.value = await platform.modelName() ?? AppConstants.modelFile;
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

  // History

  void _onThreads(List<ChatThread> all) {
    threads.assignAll(all);
    if (_thread != null && !all.any((t) => t.id == _thread)) {
      // Deleted, or replaced by a restored backup.
      _thread = null;
      messages.clear();
    }
    if (!_chosen && all.isNotEmpty) openThread(all.first.id);
  }

  Future<void> openThread(int id) async {
    if (busy) return;
    _chosen = true;
    _thread = id;
    final lines = await _repo.chatLines(id);
    if (_thread != id) return;
    messages.assignAll([
      for (final l in lines)
        ChatMessage(l.body, id: l.id, mine: l.mine, extra: ReplyExtra.decode(l.extra))
    ]);
    _toEnd();
  }

  void newChat() {
    if (busy) return;
    _chosen = true;
    _thread = null;
    messages.clear();
  }

  Future<void> deleteThread(ChatThread t) async {
    if (await AppOverlay.confirm(
        title: AppStrings.deleteChat,
        body: AppStrings.deleteChatBody,
        action: AppStrings.delete,
        danger: true)) {
      await _repo.deleteChat(t.id);
    }
  }

  Future<void> _keep(String text, {bool mine = false, ReplyExtra extra = const ReplyExtra()}) async {
    final at = DateTime.now().millisecondsSinceEpoch;
    _chosen = true;
    var thread = _thread;
    if (thread == null) {
      final start = text.characters.take(AppConstants.chatTitleChars).toString();
      final title = start == text ? text : '${start.trimRight()}…';
      thread = await _repo.startChat(title.replaceAll('\n', ' '), at);
      _thread = thread;
    }
    final id =
        await _repo.addChatLine(thread, text, at, mine: mine, extra: extra.encode());
    messages.add(ChatMessage(text, id: id, mine: mine, extra: extra));
  }

  // Asking

  /// The last few messages, short, so "and what about 20,000?" makes sense.
  String get _recent {
    final said = messages.where((m) => !m.failed && m.extra.drafts.isEmpty).toList();
    final last = said.skip(said.length > AppConstants.aiHistoryMessages
        ? said.length - AppConstants.aiHistoryMessages
        : 0);
    if (last.isEmpty) return '';
    String cut(String s) =>
        s.replaceAll(RegExp(r'\s+'), ' ').characters.take(AppConstants.aiHistoryChars).toString();
    return '\nEarlier in this chat, for context only. Look figures up again.\n'
        '${[for (final m in last) '${m.mine ? 'User' : 'You'}: ${cut(m.text)}'].join('\n')}';
  }

  List<String> _followUps(Iterable<String> all) {
    final asked = {for (final m in messages) if (m.mine) m.text.toLowerCase()};
    return {for (final q in all) if (!asked.contains(q.toLowerCase())) q}
        .take(AppConstants.followUps)
        .toList();
  }

  Future<void> send([String? preset]) async {
    final text = (preset ?? input.text).trim();
    if (text.isEmpty || state.value != AiState.idle || _saving) return;
    if (preset == null) input.clear();
    if (openDrafts.isNotEmpty && EntryWords.agreeing.hasMatch(text)) {
      await _keep(text, mine: true);
      await addAll();
      return;
    }
    if (parser.looksLikeEntries(text)) {
      final found = parser.parse(text);
      await _keep(text, mine: true);
      await _keep(AppStrings.checkCards(found.length), extra: ReplyExtra(drafts: found));
      _toEnd();
      return;
    }
    // Shows the wait at once and keeps a second tap from asking twice.
    state.value = ai.loaded ? AiState.answering : AiState.loading;
    partial.value = '';
    _stopped = false;
    final looked = <ToolResult>[];
    try {
      final recent = _recent;
      await _keep(text, mine: true);
      _toEnd();
      if (!ai.loaded) {
        final path = await platform.modelPath();
        if (path == null) {
          await check();
          return;
        }
        await ai.load(path);
      }
      state.value = AiState.answering;
      await for (final t in ai.ask(text, recent: recent, onLook: looked.add)) {
        // The app words the cards itself. The AI tends to say they are saved.
        if (looked.every((l) => l.drafts.isEmpty)) partial.value += t;
        if (_stopped) break;
      }
      final reply = partial.value.trim();
      final blocks = <String, ReplyBlock>{
        for (final l in looked)
          for (final b in l.blocks) '${b.runtimeType}${b.title}': b
      };
      final drafts = [
        for (final l in looked) if (l.drafts.isNotEmpty) l.drafts
      ].lastOrNull ?? const <EntryDraft>[];
      await _keep(
          drafts.isNotEmpty
              ? AppStrings.checkCards(drafts.length)
              : reply.isEmpty
                  ? AppStrings.noAnswer
                  : reply,
          extra: drafts.isNotEmpty
              ? ReplyExtra(drafts: drafts)
              : ReplyExtra(
                  blocks: blocks.values.toList(),
                  next: _followUps(
                      looked.isEmpty ? AppStrings.prompts : looked.last.next)));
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

  // Entry cards

  /// Cards in this chat the user has not decided on.
  List<(ChatMessage, int)> get openDrafts => [
        for (final m in messages)
          for (final (i, d) in m.extra.drafts.indexed)
            if (d.isOpen) (m, i)
      ];

  Future<void> _setDrafts(ChatMessage m, List<EntryDraft> drafts,
      [Future<void> Function()? write]) async {
    final extra = ReplyExtra(blocks: m.extra.blocks, next: m.extra.next, drafts: drafts);
    await _repo.setChatExtra(m.id!, extra.encode(), write);
    final at = messages.indexWhere((x) => x.id == m.id);
    if (at >= 0) messages[at] = ChatMessage(m.text, id: m.id, mine: m.mine, extra: extra);
  }

  ChatMessage _fresh(ChatMessage m) => messages.firstWhere((x) => x.id == m.id);

  static List<EntryDraft> _with(ChatMessage m, int i, EntryDraft d) =>
      [...m.extra.drafts]..[i] = d;

  Future<void> _last = Future.value();

  /// One card at a time, so quick taps cannot save an entry twice or undo what
  /// another card just stored.
  Future<T> _inTurn<T>(Future<T> Function() change) {
    final done = _last.then((_) => change());
    _last = done.then((_) {}, onError: (_) {});
    return done;
  }

  Future<void> changeDraft(ChatMessage m, int i, EntryDraft d) => _inTurn(() async {
        final now = _fresh(m);
        if (now.extra.drafts[i].isOpen) await _setDrafts(now, _with(now, i, d));
      });

  /// Something already recorded that looks like [d].
  LedgerItem? twin(EntryDraft d) => !d.isEntry || d.categoryId == null
      ? null
      : store.findDuplicate(
          kind: d.direction, amount: d.amount, categoryId: d.categoryId!, date: d.date);

  Future<void> _write(EntryDraft d) async {
    switch (d.kind) {
      case DraftKind.emi:
        final r = parser.openEmi(d)!;
        await _repo.setPayment(d.loanId!, r.number,
            paidOn: d.date == r.due ? null : d.date, amount: d.amount == r.emi ? null : d.amount);
      case DraftKind.cardBill:
        await _repo.addCardPayment(d.cardId!, d.amount, d.date);
      case DraftKind.expense || DraftKind.income:
        await _repo.saveEntry(EntriesCompanion.insert(
            kind: d.direction,
            amount: d.amount,
            categoryId: d.categoryId!,
            date: d.date,
            note: d.note,
            mode: Value(d.kind == DraftKind.income ? null : d.mode),
            cardId: Value(d.mode == PaymentMode.creditCard ? d.cardId : null)));
    }
  }

  /// Adds one card. False when something is missing or the user backed out.
  Future<bool> addDraft(ChatMessage m, int i, {bool ask = true}) async {
    final shown = _fresh(m).extra.drafts[i];
    if (!shown.isOpen || !parser.isComplete(shown)) return false;
    if (ask && twin(shown) != null && !await _confirmTwin(shown)) return false;
    return _inTurn(() async {
      final now = _fresh(m), d = now.extra.drafts[i];
      if (!d.isOpen || !parser.isComplete(d)) return false;
      // The next EMI depends on this one, so wait until it has been read back.
      final loan = d.kind == DraftKind.emi ? parser.openEmi(d)?.number : null;
      await _setDrafts(now, _with(now, i, d.withState(DraftState.added)), () => _write(d));
      for (var n = 0; loan != null && n < 50 && parser.openEmi(d)?.number == loan; n++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      return true;
    });
  }

  Future<bool> _confirmTwin(EntryDraft d) {
    final t = twin(d)!;
    return AppOverlay.confirm(
        title: AppStrings.duplicateTitle,
        body: t.isLoan
            ? AppStrings.duplicateEmi(t.note)
            : AppStrings.duplicateBody(t.note.isEmpty ? t.bucket : t.note,
                Fmt.exact(t.amount), Fmt.dayShort(t.date)),
        action: AppStrings.addAnyway);
  }

  Future<void> removeDraft(ChatMessage m, int i) => _inTurn(() async {
        final now = _fresh(m), d = now.extra.drafts[i];
        if (d.isOpen) await _setDrafts(now, _with(now, i, d.withState(DraftState.removed)));
      });

  /// Adds every open card that is complete, and says what happened.
  Future<void> addAll() async {
    if (_saving) return;
    _saving = true;
    try {
      final open = openDrafts;
      // Asked before anything is saved, so two equal cards in one message are
      // not taken for a repeat of each other.
      final go = <(ChatMessage, int)>[];
      for (final (m, i) in open) {
        final d = m.extra.drafts[i];
        if (parser.isComplete(d) && (twin(d) == null || await _confirmTwin(d))) go.add((m, i));
      }
      var n = 0;
      for (final (m, i) in go) {
        if (await addDraft(m, i, ask: false)) n++;
      }
      final left = openDrafts.length;
      await _keep(
          n == 0
              ? AppStrings.nothingAdded
              : left == 0
                  ? AppStrings.addedCount(n)
                  : AppStrings.addedSome(n, left),
          extra: ReplyExtra(
              next: left > 0
                  ? const []
                  : _followUps(const [AppStrings.askSafe, AppStrings.askOverspent])));
      _toEnd();
    } finally {
      _saving = false;
    }
  }

  Future<void> discardAll() async {
    for (final (m, i) in openDrafts) {
      await removeDraft(m, i);
    }
  }

  /// The list is drawn from the bottom up, so its start is the latest message.
  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients) scroll.jumpTo(0);
      });
}
