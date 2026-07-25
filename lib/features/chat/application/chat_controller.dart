import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta/features/chat/domain/chat_message.dart';

/// State for the AI chat: the transcript plus whether the assistant is
/// currently "typing" (awaiting a reply).
class ChatState {
  const ChatState({this.messages = const [], this.awaitingReply = false});

  final List<ChatMessage> messages;
  final bool awaitingReply;

  ChatState copyWith({List<ChatMessage>? messages, bool? awaitingReply}) {
    return ChatState(
      messages: messages ?? this.messages,
      awaitingReply: awaitingReply ?? this.awaitingReply,
    );
  }
}

/// Drives the chat transcript.
///
/// TODO(backend): replace [_stubReply] with a call to the `generate-insights`
/// Supabase Edge Function (which brokers Anthropic Claude server-side — the
/// API key never ships in the client). The UI contract — append a user
/// message, flip [awaitingReply], then append the assistant message — stays the
/// same, so only [send] changes.
class ChatController extends Notifier<ChatState> {
  @override
  ChatState build() => const ChatState(
        messages: [
          ChatMessage(
            role: ChatRole.assistant,
            text: "Hi! I'm your Moneta money coach. Ask me anything about your "
                'spending, savings, loans, or how to reach a goal.',
          ),
        ],
      );

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.awaitingReply) return;

    state = state.copyWith(
      messages: [
        ...state.messages,
        ChatMessage(role: ChatRole.user, text: trimmed),
      ],
      awaitingReply: true,
    );

    // Simulated latency + canned reply until the edge function is wired.
    await Future<void>.delayed(const Duration(milliseconds: 700));

    state = state.copyWith(
      messages: [
        ...state.messages,
        ChatMessage(role: ChatRole.assistant, text: _stubReply(trimmed)),
      ],
      awaitingReply: false,
    );
  }

  String _stubReply(String prompt) {
    return "I hear you: “$prompt”.\n\nI'm still learning to answer "
        'that — soon I\'ll pull from your real spending, savings, and loan '
        'data to give a proper answer.';
  }
}

final chatControllerProvider =
    NotifierProvider<ChatController, ChatState>(ChatController.new);
