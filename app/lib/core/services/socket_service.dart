import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:shared_preferences/shared_preferences.dart';

class SocketService {
  static SocketService? _instance;
  io.Socket? _socket;

  SocketService._();
  static SocketService get instance => _instance ??= SocketService._();

  bool get isConnected => _socket?.connected ?? false;

  Future<void> connect() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return;

    _socket = io.io(
      'http://172.31.200.49:3000', // Change to deployed URL
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .enableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) => print('Socket connected'));
    _socket!.onDisconnect((_) => print('Socket disconnected'));
  }

  void sendMessage(String receiverId, String content) {
    _socket?.emit('send_message', {'receiverId': receiverId, 'content': content});
  }

  void startTyping(String receiverId) {
    _socket?.emit('typing', {'receiverId': receiverId});
  }

  void stopTyping(String receiverId) {
    _socket?.emit('stop_typing', {'receiverId': receiverId});
  }

  void markRead(String senderId) {
    _socket?.emit('mark_read', {'senderId': senderId});
  }

  void onNewMessage(Function(dynamic) callback) {
    _socket?.on('new_message', callback);
  }

  void onMessageSent(Function(dynamic) callback) {
    _socket?.on('message_sent', callback);
  }

  void onUserTyping(Function(dynamic) callback) {
    _socket?.on('user_typing', callback);
  }

  void onUserStopTyping(Function(dynamic) callback) {
    _socket?.on('user_stop_typing', callback);
  }

  void offNewMessage() {
    _socket?.off('new_message');
  }

  void offUserTyping() {
    _socket?.off('user_typing');
  }

  void offUserStopTyping() {
    _socket?.off('user_stop_typing');
  }

  void onNotification(Function(dynamic) callback) {
    _socket?.on('notification', callback);
  }

  void dispose() {
    _socket?.dispose();
    _socket = null;
    _instance = null;
  }
}
