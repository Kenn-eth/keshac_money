/// Who authored a chat message.
enum ChatRole { user, assistant }

/// A single message in the AI chat transcript.
class ChatMessage {
  const ChatMessage({required this.role, required this.text});

  final ChatRole role;
  final String text;

  bool get isUser => role == ChatRole.user;
}
