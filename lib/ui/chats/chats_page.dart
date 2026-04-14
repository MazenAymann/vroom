import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vroom/models/chat.dart';
import 'package:vroom/models/chat_preview.dart';
import 'package:vroom/ui/chats/chats_cubit.dart';
import 'package:vroom/ui/chats/widgets/chat_row.dart';
import 'package:vroom/ui/chats/widgets/fancy_background.dart';
import 'package:vroom/ui/messages/chat_messages_page.dart';

class ChatsPage extends StatelessWidget {
  const ChatsPage({super.key});

  String _timeLabel(DateTime? t) {
    if (t == null) return '';
    final now = DateTime.now();
    final diff = now.difference(t);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return 'Earlier';
  }

  ChatPreview _toPreview(Chat c) {
    return ChatPreview(
      name: c.otherUserDisplayName.isEmpty ? 'User ${c.otherUserId}' : c.otherUserDisplayName,
      lastMessage: '',
      status: MessageDeliveryStatus.delivered,
      isOnline: true,
      timeLabel: _timeLabel(c.lastMessageAt),
      unreadCount: c.unreadCount,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocProvider(
      create: (_) => ChatsCubit()..load(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Chats',
            style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.2),
          ),
          centerTitle: false,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Stack(
          children: [
            const FancyBackground(),
            SafeArea(
              child: BlocBuilder<ChatsCubit, ChatsState>(
                builder: (context, state) {
                  final cubit = context.read<ChatsCubit>();

                  if (state is ChatsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is ChatsError) {
                    return RefreshIndicator(
                      onRefresh: cubit.refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        children: [
                          const SizedBox(height: 120),
                          Text(
                            'Failed to load chats.\n${state.error}',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  final chats = switch (state) {
                    ChatsLoaded(:final chats) => chats,
                    _ => const <Chat>[],
                  };
                  final previews = chats.map(_toPreview).toList(growable: false);

                  return RefreshIndicator(
                    onRefresh: cubit.refresh,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      itemCount: previews.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final chat = previews[index];
                        final chatId = chats[index].id;
                        return ChatRow(
                          chat: chat,
                          colorScheme: colorScheme,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ChatMessagesPage(
                                  chatId: chatId,
                                  title: chat.name,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

