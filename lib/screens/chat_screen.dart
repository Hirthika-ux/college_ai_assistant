import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../services/chat_service.dart';
import '../services/mock_data_service.dart';
import '../services/settings_service.dart';
import '../themes/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../models/models.dart';
import 'about_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  final FocusNode _enterKeyFocusNode = FocusNode();

  bool _isListening = false;
  bool _speechEnabled = false;
  String _drawerSearchQuery = '';
  String? _currentlySpeakingId;
  bool _isAiTyping = false;
  String _voiceLocale = 'en_IN';
  Timer? _replyTimer;

  late final AnimationController _micPulseController;

  @override
  void initState() {
    super.initState();
    _micPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _initSpeech();
    _initTts();
  }

  @override
  void dispose() {
    _replyTimer?.cancel();
    _enterKeyFocusNode.dispose();
    _micPulseController.dispose();
    _controller.dispose();
    _scrollController.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  // ── Speech ──────────────────────────────────────────────────

  void _initSpeech() async {
  final status = await Permission.microphone.request();
  if (status != PermissionStatus.granted) {
    _speechEnabled = false;
    if (mounted) setState(() {});
    return;
  }
  try {
    _speechEnabled = await _speech.initialize(
      onStatus: (s) { if (!mounted) return; },
      onError:  (e) { if (!mounted) return; },
    );
    if (mounted) setState(() {});
  } catch (_) {}
}

  void _startListening() async {
    HapticFeedback.mediumImpact();
    if (!_speechEnabled) return;
    setState(() => _isListening = true);
    _micPulseController.repeat(reverse: true);
    await _speech.listen(
      onResult: (r) => setState(() => _controller.text = r.recognizedWords),
      listenOptions: SpeechListenOptions(localeId: _voiceLocale),
    );
  }

  void _stopListening() async {
    await _speech.stop();
    _micPulseController
      ..stop()
      ..reset();
    setState(() => _isListening = false);
  }

  // ── TTS ─────────────────────────────────────────────────────

  void _initTts() {
    _flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => _currentlySpeakingId = null);
    });
    _flutterTts.setErrorHandler((_) {
      if (mounted) setState(() => _currentlySpeakingId = null);
    });
  }

  void _toggleSpeak(String id, String text) async {
    if (_currentlySpeakingId == id) {
      await _flutterTts.stop();
      setState(() => _currentlySpeakingId = null);
    } else {
      await _flutterTts.stop();
      setState(() => _currentlySpeakingId = id);
      await _flutterTts.setSpeechRate(SettingsService.instance.speechRate.value);
      final clean = text.replaceAll(
        RegExp(r'\*\*|•|[\u{1F000}-\u{1FFFF}]', unicode: true), '');
      bool hasTamil = clean.runes.any((r) => r >= 0x0B80 && r <= 0x0BFF);
      await _flutterTts.setLanguage(hasTamil ? 'ta-IN' : 'en-IN');
      await _flutterTts.speak(clean);
    }
  }

  // ── Send Message ─────────────────────────────────────────────

  void _sendMessage({String? customText}) {
    HapticFeedback.lightImpact();
    final text = (customText ?? _controller.text).trim();
    if (text.isEmpty) return;
    if (customText == null) _controller.clear();

    ChatService.instance.addMessageToActiveSession(text, true);
    _scrollToBottom();
    setState(() => _isAiTyping = true);

    _replyTimer?.cancel();
    _replyTimer = Timer(const Duration(milliseconds: 1300), () {
      try {
        final fallbackLang =
            _voiceLocale == 'ta_IN' ? AppLanguage.tamil : AppLanguage.english;
        final reply = MockDataService.getMockAIResponse(text, fallbackLang);
        ChatService.instance.addMessageToActiveSession(reply, false);
      } catch (_) {
        ChatService.instance.addMessageToActiveSession(
            "Sorry, I couldn't process that. Please try again.", false);
      } finally {
        if (mounted) {
          setState(() => _isAiTyping = false);
          _scrollToBottom();
        }
      }
    });
  }

  void _regenerateResponse() {
    final active = ChatService.instance.activeSessionNotifier.value;
    if (active == null || active.messages.isEmpty) return;

    final lastUserMsg = active.messages.lastWhere(
      (m) => m.isUser,
      orElse: () => ChatMessage(id: '', text: '', isUser: true, timestamp: DateTime.now()),
    );
    if (lastUserMsg.text.isEmpty) return;

    ChatService.instance.removeLastMessageFromActiveSession();

    setState(() => _isAiTyping = true);

    _replyTimer?.cancel();
    _replyTimer = Timer(const Duration(milliseconds: 700), () {
      try {
        final fallbackLang =
            _voiceLocale == 'ta_IN' ? AppLanguage.tamil : AppLanguage.english;
        final reply = MockDataService.getMockAIResponse(lastUserMsg.text, fallbackLang);
        ChatService.instance.addMessageToActiveSession(reply, false);
      } catch (_) {
        ChatService.instance.addMessageToActiveSession(
            "Sorry, I couldn't process that. Please try again.", false);
      } finally {
        if (mounted) {
          setState(() => _isAiTyping = false);
          _scrollToBottom();
        }
      }
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  // ── Markdown Parsing ─────────────────────────────────────────

  List<TextSpan> _parseMarkdown(BuildContext context, String text, TextStyle base) {
    final spans = <TextSpan>[];
    final re = RegExp(r'(\*\*.*?\*\*)');
    int start = 0;
    for (final m in re.allMatches(text)) {
      if (m.start > start) {
        spans.add(TextSpan(text: text.substring(start, m.start), style: base));
      }
      spans.add(TextSpan(
        text: text.substring(m.start + 2, m.end - 2),
        style: base.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : AppColors.textPrimary,
        ),
      ));
      start = m.end;
    }
    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start), style: base));
    }
    return spans;
  }

  // ── BUILD ────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<AppLanguage>(
      valueListenable: ChatService.instance.languageNotifier,
      builder: (ctx, lang, _) {
        return ValueListenableBuilder<ChatSession?>(
          valueListenable: ChatService.instance.activeSessionNotifier,
          builder: (ctx, activeSession, _) {
            final messages  = activeSession?.messages ?? [];
            final isNewChat = messages.length <= 1 && !_isAiTyping;

            return Scaffold(
              backgroundColor: isDark ? const Color(0xFF212121) : Colors.white,
              appBar: _buildAppBar(isDark, activeSession),
              drawer: _buildDrawer(context, isDark, lang, activeSession),
              body: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: messages.isEmpty
                          ? _buildEmptyState(isDark)
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 0, vertical: 8),
                              itemCount: messages.length + (_isAiTyping ? 1 : 0),
                              itemBuilder: (_, i) {
                                if (i == messages.length) {
                                  return _buildTypingBubble(isDark);
                                }
                                return _buildBubble(
                                    context, messages[i], isDark);
                              },
                            ),
                    ),
                    if (isNewChat) _buildChips(isDark, lang),
                    _buildInputBar(context, isDark, lang),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ── AppBar ───────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(bool isDark, ChatSession? active) {
    return AppBar(
      backgroundColor: isDark ? const Color(0xFF212121) : Colors.white,
      elevation: 0,
      titleSpacing: 0,
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: AppColors.primaryGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.smart_toy_rounded,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              active?.title ?? 'Campus AI',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      iconTheme: IconThemeData(
          color: isDark ? Colors.white : AppColors.textPrimary),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit_outlined, size: 20),
          tooltip: 'New Chat',
          onPressed: () {
            ChatService.instance.startNewSession();
            _scrollToBottom();
          },
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: isDark ? const Color(0xFF2D2D2D) : Colors.grey.shade200,
        ),
      ),
    );
  }

  // ── Empty State ──────────────────────────────────────────────

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: AppColors.primaryGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.smart_toy_rounded,
                color: Colors.white, size: 36),
          ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
          const SizedBox(height: 20),
          Text(
            'How can I help you today?',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ).animate().fade(delay: 200.ms),
          const SizedBox(height: 8),
          Text(
            'Ask me anything about your college — in English or Tamil',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ).animate().fade(delay: 350.ms),
        ],
      ),
    );
  }

  // ── Chat Bubble ──────────────────────────────────────────────

  Widget _buildBubble(BuildContext context, ChatMessage msg, bool isDark) {
    final isUser = msg.isUser;

    if (isUser) {
      // ── User bubble (right, gradient) ──
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(
              left: 64, right: 16, top: 4, bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: AppColors.primaryGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: RichText(
            text: TextSpan(
              children: _parseMarkdown(
                context,
                msg.text,
                GoogleFonts.inter(
                    fontSize: 14.5, height: 1.5, color: Colors.white),
              ),
            ),
          ),
        ),
      ).animate().fade(duration: 250.ms).slideY(
          begin: 0.05, end: 0, duration: 250.ms, curve: Curves.easeOut);
    }

    // ── AI bubble (ChatGPT style — full width row with icon) ──
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF7F7F8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bot icon
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: AppColors.primaryGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.smart_toy_rounded,
                color: Colors.white, size: 17),
          ),
          const SizedBox(width: 12),
          // Message + actions
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    children: _parseMarkdown(
                      context,
                      msg.text,
                      GoogleFonts.inter(
                        fontSize: 14.5,
                        height: 1.6,
                        color: isDark
                            ? Colors.grey.shade100
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _actionBtn(
                      icon: Icons.copy_rounded,
                      tooltip: 'Copy',
                      color: Colors.grey.shade400,
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: msg.text));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Copied!'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 4),
                    _actionBtn(
                      icon: _currentlySpeakingId == msg.id
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      tooltip: _currentlySpeakingId == msg.id
                          ? 'Stop'
                          : 'Speak',
                      color: _currentlySpeakingId == msg.id
                          ? AppColors.primary
                          : Colors.grey.shade400,
                      onTap: () => _toggleSpeak(msg.id, msg.text),
                    ),
                    const SizedBox(width: 4),
                    _actionBtn(
                      icon: Icons.refresh_rounded,
                      tooltip: 'Regenerate',
                      color: Colors.grey.shade400,
                      onTap: () => _regenerateResponse(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fade(duration: 300.ms).scale(
      begin: const Offset(0.96, 0.96),
      end: const Offset(1.0, 1.0),
      duration: 300.ms,
      curve: Curves.easeOutBack,
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required String tooltip,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Tooltip(
            message: tooltip,
            child: Icon(icon, size: 15, color: color),
          ),
        ),
      ),
    );
  }

  // ── Typing Bubble ────────────────────────────────────────────

  Widget _buildTypingBubble(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF7F7F8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: AppColors.primaryGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.smart_toy_rounded,
                color: Colors.white, size: 17),
          ),
          const SizedBox(width: 12),
          const ShimmerBubble(),
        ],
      ),
    );
  }

  // ── Suggestion Chips ─────────────────────────────────────────

  Widget _buildChips(bool isDark, AppLanguage lang) {
    final questions = MockDataService.getSuggestedQuestions(lang);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: questions.map((q) {
          return GestureDetector(
            onTap: () => _sendMessage(customText: q),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF3D3D3D)
                      : Colors.grey.shade300,
                ),
              ),
              child: Text(
                q,
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.grey.shade300 : AppColors.textPrimary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Input Bar ────────────────────────────────────────────────

  Widget _buildInputBar(BuildContext context, bool isDark, AppLanguage lang) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF212121) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF2D2D2D) : Colors.grey.shade200,
          ),
        ),
      ),
      child: Row(
        children: [
          // Locale toggle
          GestureDetector(
            onTap: () => setState(() {
              _voiceLocale = _voiceLocale == 'en_IN' ? 'ta_IN' : 'en_IN';
            }),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF2D2D2D)
                    : const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _voiceLocale == 'ta_IN'
                      ? AppColors.primary
                      : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Text(
                _voiceLocale == 'ta_IN' ? 'தமிழ்' : 'EN',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Text field
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF2D2D2D)
                    : const Color(0xFFF4F4F4),
                borderRadius: BorderRadius.circular(24),
              ),
              child: KeyboardListener(
                focusNode: _enterKeyFocusNode,
                onKeyEvent: (event) {
                  if (event is KeyDownEvent &&
                      event.logicalKey == LogicalKeyboardKey.enter &&
                      !HardwareKeyboard.instance.isLogicalKeyPressed(
                          LogicalKeyboardKey.shiftLeft) &&
                      !HardwareKeyboard.instance.isLogicalKeyPressed(
                          LogicalKeyboardKey.shiftRight)) {
                    _sendMessage();
                  }
                },
                child: TextField(
                  controller: _controller,
                  keyboardType: TextInputType.multiline,
                  minLines: 1,
                  maxLines: 4,
                  style: GoogleFonts.inter(
                    fontSize: 14.5,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: _voiceLocale == 'ta_IN'
                        ? 'கேள்வி கேளுங்கள்...'
                        : 'Message Campus AI...',
                    hintStyle: GoogleFonts.inter(
                      color: Colors.grey.shade500,
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Mic button
          AnimatedBuilder(
            animation: _micPulseController,
            builder: (_, child) {
              final scale =
                  _isListening ? (1.0 + _micPulseController.value * 0.15) : 1.0;
              return Transform.scale(scale: scale, child: child);
            },
            child: GestureDetector(
              onTap: _speechEnabled
                  ? (_isListening ? _stopListening : _startListening)
                  : () async {
                      final status = await Permission.microphone.status;
                      if (status.isPermanentlyDenied) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Microphone permission denied. Enable it in Settings.'),
                            action: SnackBarAction(
                              label: 'Settings',
                              onPressed: () => openAppSettings(),
                            ),
                            duration: const Duration(seconds: 4),
                          ),
                        );
                      } else {
                        _initSpeech();
                      }
                    },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _isListening
                      ? Colors.red.withValues(alpha: 0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  _isListening ? Icons.mic_rounded : Icons.mic_none_outlined,
                  color: _isListening
                      ? Colors.red
                      : Colors.grey.shade500,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          // Send button
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: AppColors.primaryGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.arrow_upward_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  // ── Drawer ───────────────────────────────────────────────────

  Widget _buildDrawer(BuildContext context, bool isDark, AppLanguage lang,
      ChatSession? activeSession) {
    return Drawer(
      backgroundColor:
          isDark ? const Color(0xFF171717) : const Color(0xFFF9F9F9),
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: AppColors.primaryGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.smart_toy_rounded,
                          color: Colors.white, size: 40),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.translate_rounded,
                                color: Colors.white, size: 13),
                            const SizedBox(width: 5),
                            Text(
                              'Bilingual',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Campus AI',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Your College Assistant',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: StatefulBuilder(builder: (ctx, setDrawer) {
                final allSessions =
                    ChatService.instance.sessionsNotifier.value;
                final filtered = allSessions.where((s) {
                  if (_drawerSearchQuery.isEmpty) return true;
                  final q = _drawerSearchQuery.toLowerCase();
                  return s.title.toLowerCase().contains(q) ||
                      s.messages.any((m) => m.text.toLowerCase().contains(q));
                }).toList();

                return ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _drawerTile(
                      icon: Icons.add_comment_outlined,
                      label: 'New Chat',
                      isDark: isDark,
                      highlight: true,
                      onTap: () {
                        ChatService.instance.startNewSession();
                        Navigator.pop(context);
                      },
                    ),
                    const Divider(height: 1),

                    // Search
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                      child: TextField(
                        onChanged: (v) =>
                            setDrawer(() => _drawerSearchQuery = v),
                        style: GoogleFonts.inter(fontSize: 13.5),
                        decoration: InputDecoration(
                          hintText: 'Search chats...',
                          prefixIcon:
                              const Icon(Icons.search_rounded, size: 18),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 9),
                          fillColor: isDark
                              ? const Color(0xFF2D2D2D)
                              : Colors.white,
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: isDark
                                    ? const Color(0xFF3D3D3D)
                                    : Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: isDark
                                    ? const Color(0xFF3D3D3D)
                                    : Colors.grey.shade300),
                          ),
                        ),
                      ),
                    ),

                    // History
                    if (filtered.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        child: Text(
                          'RECENT CHATS',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ),
                      ...filtered.map((s) {
                        final isActive = s.id == activeSession?.id;
                        return Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.primary.withValues(alpha: 0.1)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListTile(
                            dense: true,
                            leading: Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 16,
                              color: isActive
                                  ? AppColors.primary
                                  : Colors.grey.shade500,
                            ),
                            title: Text(
                              s.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontWeight: isActive
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 13.5,
                                color: isActive
                                    ? AppColors.primary
                                    : (isDark
                                        ? Colors.white
                                        : AppColors.textPrimary),
                              ),
                            ),
                            trailing: IconButton(
                              icon: Icon(Icons.delete_outline_rounded,
                                  size: 15, color: Colors.grey.shade400),
                              onPressed: () {
                                ChatService.instance.deleteSession(s.id);
                                setDrawer(() {});
                              },
                            ),
                            onTap: () {
                              ChatService.instance.selectSession(s.id);
                              Navigator.pop(context);
                              _scrollToBottom();
                            },
                          ),
                        );
                      }),
                      const Divider(height: 14),
                    ],

                    // About
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                      child: Text(
                        'MORE',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ),
                    _drawerTile(
                      icon: Icons.info_outline_rounded,
                      label: 'About',
                      isDark: isDark,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AboutScreen()),
                        );
                      },
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerTile({
    required IconData icon,
    required String label,
    required bool isDark,
    required VoidCallback onTap,
    bool highlight = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: highlight
            ? AppColors.primary
            : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
        size: 20,
      ),
      title: Text(
        label,
        style: GoogleFonts.inter(
          fontWeight: highlight ? FontWeight.w800 : FontWeight.w500,
          fontSize: 14,
          color: highlight
              ? AppColors.primary
              : (isDark ? Colors.white : AppColors.textPrimary),
        ),
      ),
      onTap: onTap,
    );
  }
}