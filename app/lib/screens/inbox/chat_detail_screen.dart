import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/services/message_service.dart';
import '../../core/services/socket_service.dart';

class ChatDetailScreen extends StatefulWidget {
  final String name;
  final String avatarUrl;
  final String partnerId;

  const ChatDetailScreen({
    super.key,
    required this.name,
    required this.avatarUrl,
    required this.partnerId,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  List<dynamic> _messages = [];
  bool _loading = true;
  bool _partnerTyping = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _setupSocket();
  }

  Future<void> _loadMessages() async {
    try {
      final response = await MessageService.getMessages(widget.partnerId);
      if (response['status'] == 'success') {
        setState(() => _messages = response['data'] ?? []);
        _scrollToBottom();
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  void _setupSocket() {
    final socket = SocketService.instance;
    socket.onNewMessage((data) {
      if (data['senderId'] == widget.partnerId) {
        setState(() => _messages.add(data));
        _scrollToBottom();
        socket.markRead(widget.partnerId);
      }
    });
    socket.onUserTyping((data) {
      if (data['userId'] == widget.partnerId) setState(() => _partnerTyping = true);
    });
    socket.onUserStopTyping((data) {
      if (data['userId'] == widget.partnerId) setState(() => _partnerTyping = false);
    });
    socket.markRead(widget.partnerId);
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    });
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    SocketService.instance.sendMessage(widget.partnerId, text);
    setState(() {
      _messages.add({'content': text, 'senderId': 'me', 'createdAt': DateTime.now().toIso8601String()});
    });
    _controller.clear();
    SocketService.instance.stopTyping(widget.partnerId);
    _scrollToBottom();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    SocketService.instance.offNewMessage();
    SocketService.instance.offUserTyping();
    SocketService.instance.offUserStopTyping();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: () => Navigator.pop(context)),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.background,
              backgroundImage: widget.avatarUrl.isNotEmpty ? NetworkImage(widget.avatarUrl) : null,
              child: widget.avatarUrl.isEmpty ? Text(widget.name[0], style: AppTextStyles.labelMedium) : null,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.name, style: AppTextStyles.labelMedium),
                Text(_partnerTyping ? 'typing...' : 'Online', style: AppTextStyles.caption.copyWith(color: AppColors.foundTeal)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: _messages.length,
                    itemBuilder: (context, i) {
                      final msg = _messages[i];
                      final isMe = msg['senderId'] == 'me' || msg['senderId'] != widget.partnerId;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Align(
                          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isMe ? AppColors.primary : AppColors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: Radius.circular(isMe ? 16 : 4),
                                bottomRight: Radius.circular(isMe ? 4 : 16),
                              ),
                            ),
                            child: Text(msg['content'] ?? '', style: AppTextStyles.bodyMedium.copyWith(color: isMe ? AppColors.white : AppColors.textPrimary)),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Input
          Container(
            padding: EdgeInsets.fromLTRB(12, 10, 8, 10 + MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(color: AppColors.white, border: Border(top: BorderSide(color: AppColors.border, width: 0.5))),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(21)),
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: AppTextStyles.bodySmall,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onChanged: (text) {
                        if (text.isNotEmpty) {
                          SocketService.instance.startTyping(widget.partnerId);
                        } else {
                          SocketService.instance.stopTyping(widget.partnerId);
                        }
                      },
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _send,
                  child: Container(
                    width: 38, height: 38,
                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                    child: const Icon(Icons.send, color: AppColors.white, size: 16),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
