import 'package:flutter/foundation.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';

import '../core/constants/app_constants.dart';
import 'finance_tools.dart';

/// Runs Gemma 4 E2B on the phone. No network is involved.
class AiService {
  AiService(this.tools);
  final FinanceTools tools;

  InferenceModel? _model;
  InferenceChat? _chat;
  bool _engineReady = false;

  bool get loaded => _model != null;

  Future<void> load(String path) async {
    if (_model != null) return;
    if (!_engineReady) {
      await FlutterEdgeAi.initialize(inferenceEngines: const [LiteRtLmEngine()]);
      _engineReady = true;
    }
    await FlutterEdgeAi.installModel(
      modelType: ModelType.gemma4,
      fileType: ModelFileType.litertlm,
    ).fromFile(path).install();
    Future<InferenceModel> open(PreferredBackend b) => FlutterEdgeAi.getActiveModel(
        maxTokens: AppConstants.aiContextTokens, preferredBackend: b);
    try {
      _model = await open(PreferredBackend.gpu);
    } catch (e) {
      debugPrint('GPU unavailable, using CPU: $e');
      _model = await open(PreferredBackend.cpu);
    }
  }

  /// A new session for each question: the model's memory is small, so it gets
  /// the last few messages in short instead of the whole chat.
  Future<InferenceChat> _open(String recent) async {
    await resetChat();
    return _chat = await _model!.openChat(
        temperature: AppConstants.aiTemperature,
        topK: AppConstants.aiTopK,
        maxOutputTokens: AppConstants.aiMaxOutput,
        supportsFunctionCalls: true,
        systemInstruction: tools.instructions + recent,
        tools: [
          for (final s in tools.specs)
            Tool(name: s.name, description: s.description, parameters: s.schema)
        ],
      );
  }

  /// Streams the reply, running lookups the model asks for along the way.
  /// [recent] is what was said before, and [onLook] gets what each lookup found.
  Stream<String> ask(String question,
      {String recent = '', required void Function(ToolResult) onLook}) async* {
    tools.question = question;
    final chat = await _open(recent);
    await chat.addQueryChunk(Message.text(text: question, isUser: true));
    for (var round = 0; round <= AppConstants.aiToolRounds; round++) {
      final calls = <FunctionCallResponse>[];
      await for (final r in chat.generateChatResponseAsync()) {
        switch (r) {
          case TextResponse(:final token):
            yield token;
          case FunctionCallResponse():
            calls.add(r);
          case ParallelFunctionCallResponse(calls: final many):
            calls.addAll(many);
          case ThinkingResponse():
            break;
        }
      }
      if (calls.isEmpty) return;
      for (final c in calls) {
        final found = tools.look(c.name, c.args);
        onLook(found);
        // The app answers this one itself.
        if (found.said != null) return;
        await chat.addQueryChunk(Message.toolResponse(
            toolName: c.name, response: found.data, toolCallId: c.id));
      }
    }
  }

  Future<void> stop() async => _chat?.stopGeneration();

  Future<void> resetChat() async {
    final c = _chat;
    _chat = null;
    await c?.close();
  }

  Future<void> unload() async {
    await resetChat();
    final m = _model;
    _model = null;
    await m?.close();
  }
}
