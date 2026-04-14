import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vroom/models/chat_message.dart';
import 'package:vroom/ui/messages/chat_messages_cubit.dart';

class ChatMessagesPage extends StatefulWidget {
  const ChatMessagesPage({
    super.key,
    required this.chatId,
    this.title,
    this.currentUserId,
  });

  final int chatId;
  final String? title;
  final int? currentUserId;

  @override
  State<ChatMessagesPage> createState() => _ChatMessagesPageState();
}

class _ChatMessagesPageState extends State<ChatMessagesPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChatMessagesCubit(chatId: widget.chatId)..load(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: Text(widget.title?.trim().isNotEmpty == true ? widget.title! : 'Chat #${widget.chatId}'),
            ),
            body: Column(
              children: [
                Expanded(
                  child: BlocBuilder<ChatMessagesCubit, ChatMessagesState>(
                    builder: (context, state) {
                      final cubit = context.read<ChatMessagesCubit>();

                      if (state is ChatMessagesLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (state is ChatMessagesError) {
                        return RefreshIndicator(
                          onRefresh: cubit.refresh,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(16),
                            children: [
                              const SizedBox(height: 120),
                              Text(
                                'Failed to load messages.\n${state.error}',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      }

                      final messages = switch (state) {
                        ChatMessagesLoaded(:final messages) => messages,
                        _ => const <ChatMessage>[],
                      };

                      return RefreshIndicator(
                        onRefresh: cubit.refresh,
                        child: ListView.separated(
                          reverse: true,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          itemCount: messages.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final m = messages[index];
                            return _MessageBubble(
                              message: m,
                              currentUserId: widget.currentUserId,
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
                _Composer(
                  controller: _controller,
                  onSend: () async {
                    final cubit = context.read<ChatMessagesCubit>();
                    final text = _controller.text;
                    _controller.clear();
                    await cubit.sendText(text);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.currentUserId,
  });

  final ChatMessage message;
  final int? currentUserId;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isMe = currentUserId != null && message.senderId == currentUserId;
    final bg = isMe ? cs.primary.withValues(alpha: 0.18) : cs.surface.withValues(alpha: 0.10);
    final fg = isMe ? cs.onPrimary : cs.onSurface;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.onSurface.withValues(alpha: 0.10)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Text(
              message.content,
              style: TextStyle(color: fg),
            ),
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.onSend,
  });

  final TextEditingController controller;
  final Future<void> Function() onSend;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final border = cs.onSurface.withValues(alpha: 0.10);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: cs.surface.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: const InputDecoration(
                    hintText: 'Message…',
                    border: InputBorder.none,
                  ),
                ),
              ),
              IconButton(
                onPressed: onSend,
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

