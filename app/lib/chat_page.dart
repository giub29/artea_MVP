
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api.dart';
import 'models.dart';

/// Chat con l'assistente AI su una singola opera.
class ChatPage extends StatefulWidget {
  final Artwork artwork;

  const ChatPage({super.key, required this.artwork});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<ChatMessage> _messages = [];

  bool _sending = false;

  @override
  void initState() {
    super.initState();

    _messages.add(ChatMessage(
      text: 'Ciao! Sono Artèa. Chiedimi tutto su «${widget.artwork.title}».',
      fromUser: false,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final question = _controller.text.trim();
    if (question.isEmpty || _sending) return;

    setState(() {
      _messages.add(ChatMessage(text: question, fromUser: true));
      _sending = true;
      _controller.clear();
    });

    _scrollDown();

    String answer;

    try {
      answer = await api.askQuestion(
        artworkId: widget.artwork.id,
        question: question,
      );
    } catch (e) {
      answer = errorText(e);
    }

    if (!mounted) return;

    setState(() {
      _messages.add(ChatMessage(text: answer, fromUser: false));
      _sending = false;
    });

    _scrollDown();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Row(
          children: [
            const Icon(
              Icons.auto_awesome,
              size: 23,
              color: Color(0xFFFFFDF9),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Artèa',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.artwork.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFFFE9E8),
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_sending ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return const _Bubble(
                    text: 'Artèa sta scrivendo…',
                    fromUser: false,
                  );
                }

                final message = _messages[index];

                return _Bubble(
                  text: message.text,
                  fromUser: message.fromUser,
                );
              },
            ),
          ),

          // Area di scrittura
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              decoration: const BoxDecoration(
                color: Color(0xFFFFFDF9),
                border: Border(
                  top: BorderSide(
                    color: Color(0xFFE9D9D5),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(1000),
                      ],
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Chiedi qualcosa sull’opera...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF9B8985),
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF7F0E5),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: const BorderSide(
                            color: Color(0xFFE9D9D5),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: const BorderSide(
                            color: Color(0xFFA65F72),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  IconButton.filled(
                    onPressed: _sending ? null : _send,
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFA65F72),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFC58B98),
                      fixedSize: const Size(50, 50),
                    ),
                    icon: const Icon(Icons.send_rounded),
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

class _Bubble extends StatelessWidget {
  final String text;
  final bool fromUser;

  const _Bubble({
    required this.text,
    required this.fromUser,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: fromUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 7),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.80,
        ),
        decoration: BoxDecoration(
          color: fromUser
              ? const Color(0xFFA65F72)
              : const Color(0xFFFFFDF9),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(fromUser ? 18 : 4),
            bottomRight: Radius.circular(fromUser ? 4 : 18),
          ),
          border: fromUser
              ? null
              : Border.all(
            color: const Color(0xFFDCE0D5),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            color: fromUser
                ? const Color(0xFFFFFDF9)
                : const Color(0xFF493A39),
          ),
        ),
      ),
    );
  }
}
