import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/contact.dart';
import '../models/message.dart';
import '../services/api_service.dart';

class ChatView extends StatefulWidget {
  final Contact contact;
  const ChatView({Key? key, required this.contact}) : super(key: key);

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final ApiService _apiService = ApiService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Message> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    try {
      final messages = await _apiService.fetchMessagesForContact(widget.contact.id);
      setState(() {
        _messages = messages;
        _isLoading = false;
        _error = null;
      });
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _error = 'Failed to load messages from server.';
        _isLoading = false;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();
    setState(() {
      _isSending = true;
    });

    final newMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      contactID: widget.contact.id,
      dateTime: DateTime.now(),
      type: 'sent',
      message: text,
    );

    final messenger = ScaffoldMessenger.of(context);
    try {
      // Save sent message to json-server
      await _apiService.sendMessage(newMessage);
      await _loadMessages();

      // Simulate a response from the contact
      _simulateResponse(text);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Failed to send message: $e')),
      );
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  void _simulateResponse(String userMsg) async {
    await Future.delayed(const Duration(seconds: 1)); // Wait 1 second

    String responseText = '';
    final lower = userMsg.toLowerCase();
    if (lower.contains('slt') || lower.contains('salut') || lower.contains('hello') || lower.contains('hi')) {
      responseText = 'Salut ! Comment ça va ?';
    } else if (lower.contains('comment tu vas') || lower.contains('ça va')) {
      responseText = 'Je vais très bien, merci ! Et toi ?';
    } else if (lower.contains('projet') || lower.contains('flutter')) {
      responseText = 'Le projet Flutter avance bien !';
    } else {
      responseText = 'OK, bien reçu !';
    }

    final reply = Message(
      id: (DateTime.now().millisecondsSinceEpoch ~/ 1000) + 1,
      contactID: widget.contact.id,
      dateTime: DateTime.now(),
      type: 'received',
      message: responseText,
    );

    try {
      await _apiService.sendMessage(reply);
      await _loadMessages();
    } catch (e) {
      debugPrint('Failed to send automated reply: $e');
    } finally {
      setState(() {
        _isSending = false;
      });
    }
  }

  Widget _buildMessageBubble(Message msg) {
    final isMe = msg.type == 'sent';
    final bubbleColor = isMe ? Colors.deepOrange : Colors.grey.shade200;
    final textColor = isMe ? Colors.white : Colors.black87;
    final align = isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final timeStr = DateFormat('HH:mm').format(msg.dateTime);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Column(
        crossAxisAlignment: align,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
                bottomRight: isMe ? Radius.zero : const Radius.circular(16),
              ),
            ),
            child: Text(
              msg.message,
              style: TextStyle(color: textColor, fontSize: 16),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            timeStr,
            style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Hero(
              tag: 'avatar-${widget.contact.id}',
              child: CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(widget.contact.profile),
                backgroundColor: Colors.orange.shade100,
                child: widget.contact.profile.isEmpty
                    ? const Icon(Icons.person, color: Colors.orange)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.contact.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(widget.contact.type, style: const TextStyle(fontSize: 12, color: Colors.white70)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_error!, style: const TextStyle(color: Colors.red)),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                              onPressed: _loadMessages,
                              child: const Text('Retry', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      )
                    : _messages.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey.shade300),
                                const SizedBox(height: 16),
                                const Text('No messages yet. Start the conversation!', style: TextStyle(color: Colors.grey)),
                              ],
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            itemCount: _messages.length,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            itemBuilder: (context, index) {
                              return _buildMessageBubble(_messages[index]);
                            },
                          ),
          ),
          if (_isSending)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Typing...', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  offset: const Offset(0, -1),
                  blurRadius: 4,
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: Colors.deepOrange,
                    radius: 22,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 20),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
