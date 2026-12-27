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

  Future<InferenceChat> _open() async => _chat ??= await _model!.openChat(
        temperature: AppConstants.aiTemperature,
        topK: AppConstants.aiTopK,
        maxOutputTokens: AppConstants.aiMaxOutput,
        supportsFunctionCalls: true,
        systemInstruction: tools.instructions,
        tools: [
          for (final s in tools.specs)
            Tool(name: s.name, description: s.description, parameters: s.schema)
        ],
      );

  /// Streams the reply, running lookups the model asks for along the way.
  Stream<String> ask(String question) async* {
    final chat = await _open();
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
        await chat.addQueryChunk(Message.toolResponse(
            toolName: c.name, response: tools.call(c.name, c.args), toolCallId: c.id));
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
