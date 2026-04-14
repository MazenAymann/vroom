import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vroom/api/chats_api.dart';
import 'package:vroom/models/chat.dart';

sealed class ChatsState {
  const ChatsState();
}

final class ChatsLoading extends ChatsState {
  const ChatsLoading();
}

final class ChatsLoaded extends ChatsState {
  const ChatsLoaded(this.chats);
  final List<Chat> chats;
}

final class ChatsError extends ChatsState {
  const ChatsError(this.error);
  final Object error;
}

class ChatsCubit extends Cubit<ChatsState> {
  ChatsCubit({ChatsApi? api})
      : _api = api ?? ChatsApi(),
        super(const ChatsLoading());

  final ChatsApi _api;

  Future<void> load() async {
    emit(const ChatsLoading());
    try {
      final chats = await _api.listChats();
      emit(ChatsLoaded(chats));
    } catch (e) {
      emit(ChatsError(e));
    }
  }

  Future<void> refresh() async {
    try {
      final chats = await _api.listChats();
      emit(ChatsLoaded(chats));
    } catch (e) {
      emit(ChatsError(e));
    }
  }
}

