import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_theme.dart';

import '../chatbot/chat_message.dart';
import '../chatbot/chatbot_service.dart';
import '../chatbot/chat_bubble.dart';
import '../chatbot/quick_reply.dart';
import '../chatbot/typing_indicator.dart';
import '../chatbot/voice_service.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({Key? key}) : super(key: key);

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  String _voiceText = '';
  final TextEditingController _controller =
      TextEditingController();

  final ScrollController _scrollController =
      ScrollController();

  bool _isTyping = false;

  final List<ChatMessage> _messages = [
    ChatMessage(
      text:
          'Halo, selamat datang di SafeMind AI Support. Saya siap membantu Anda. Silakan ceritakan apa yang Anda rasakan atau tanyakan apa yang ingin Anda ketahui.',
      isBot: true,
      time: '09:00',
    ),
  ];
  final List<String> _quickReplies = [
    'Saya merasa cemas',
    'Bagaimana cara mengatasi stres?',
    'Saya ingin konsultasi psikolog',
    'Tips tidur yang baik',
  ];

  void _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final now = TimeOfDay.now();

    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      _messages.add(
        ChatMessage(
          text: text.trim(),
          isBot: false,
          time: timeStr,
        ),
      );

      _isTyping = true;
    });

    _controller.clear();

    _scrollToBottom();
    await Future.delayed(
      const Duration(seconds: 1),
    );

    final response =
        ChatbotService.getResponse(text);

    if (!mounted) return;

    setState(() {
      _messages.add(
        ChatMessage(
          text: response.message,
          isBot: true,
          time: timeStr,
        ),
      );
      _isTyping = false;
    });

    _scrollToBottom();
  }

    Future<void> _toggleVoice() async {

      if (VoiceService.isListening) return;

      setState(() {});

      await VoiceService.startListening(
        onFinalResult: (text) {

          if (text.trim().isNotEmpty) {

            _sendMessage(text);
          }

          setState(() {});
        },
      );
    }
    
  void _scrollToBottom() {
    Future.delayed(
      const Duration(milliseconds: 200),
      () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration:
                const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(
              top: 52,
              left: 20,
              right: 20,
              bottom: 20,
            ),
            decoration: const BoxDecoration(
              gradient:
                  AppTheme.primaryGradientVertical,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () =>
                      Navigator.pop(context),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color:
                          Colors.white.withOpacity(0.2),
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color:
                        Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.smart_toy_outlined,
                    color: Colors.white,
                    size: 24,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SafeMind AI Support',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration:
                                const BoxDecoration(
                              color:
                                  Color(0xFF4CAF50),
                              shape: BoxShape.circle,
                            ),
                          ),

                          const SizedBox(width: 5),

                          const Text(
                            'Online',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // CHAT LIST
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      16,
                      16,
                      8,
                    ),
                    itemCount:
                        _messages.length +
                        (_isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_isTyping &&
                          index == _messages.length) {
                        return const TypingIndicator();
                      }

                      final msg = _messages[index];

                      return ChatBubble(
                        text: msg.text,
                        isBot: msg.isBot,
                        time: msg.time,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // QUICK REPLY
          if (_messages.length <= 2)
            Container(
              height: 42,
              margin:
                  const EdgeInsets.only(bottom: 6),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                itemCount: _quickReplies.length,
                itemBuilder: (context, index) {
                  return QuickReply(
                    text: _quickReplies[index],
                    onTap: () {
                      _sendMessage(
                        _quickReplies[index],
                      );
                    },
                  );
                },
              ),
            ),

          // INPUT
          Container(
            padding: const EdgeInsets.fromLTRB(
              16,
              10,
              16,
              20,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: AppColors.gradientStart
                      .withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius:
                          BorderRadius.circular(24),
                      border: Border.all(
                        color:
                            AppColors.cardBorder,
                        width: 1.2,
                      ),
                    ),
                    child: TextField(
                      controller: _controller,
                      maxLines: null,
                      decoration:
                          const InputDecoration(
                        hintText:
                            'Ketik pesan Anda...',
                        border: InputBorder.none,
                        contentPadding:
                            EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                      onSubmitted: _sendMessage,
                    ),
                  ),
                ),

                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _toggleVoice,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: VoiceService.isListening
                          ? Colors.red
                          : Colors.grey.shade200,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      VoiceService.isListening
                          ? Icons.mic
                          : Icons.mic_none,
                      color: Colors.black,
                    ),
                  ),
                ),

                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () =>
                      _sendMessage(
                    _controller.text,
                  ),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient:
                          AppTheme.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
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