import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import 'login_screen.dart';
import 'registration_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatMessage {
  const _ChatMessage({
    required this.text,
    required this.isUser,
    this.sources = const [],
    this.warnings = const [],
  });

  final String text;
  final bool isUser;
  final List<Map<String, dynamic>> sources;
  final List<String> warnings;
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];

  String? _conversationId;
  bool _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? suggestion]) async {
    final provider = context.read<AppProvider>();
    final token = provider.apiService.authToken;
    final text = (suggestion ?? _messageController.text).trim();
    if (text.isEmpty || _isSending || token == null || token.isEmpty) return;

    _messageController.clear();
    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      _isSending = true;
    });
    _scrollToLatest();

    try {
      final response = await provider.apiService.sendChatMessage(
        message: text,
        conversationId: _conversationId,
        language: provider.currentLocale.languageCode,
      );
      if (!mounted) return;

      final sourceData = response['sources'];
      final sources = sourceData is List
          ? sourceData
                .whereType<Map>()
                .map((source) => Map<String, dynamic>.from(source))
                .toList()
          : <Map<String, dynamic>>[];
      final warningData = response['warnings'];
      final warnings = warningData is List
          ? warningData.map((warning) => warning.toString()).toList()
          : <String>[];

      setState(() {
        _conversationId = response['conversation_id'] as String?;
        _messages.add(
          _ChatMessage(
            text: response['answer']?.toString() ?? '',
            isUser: false,
            sources: sources,
            warnings: warnings,
          ),
        );
        _isSending = false;
      });
      _scrollToLatest();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSending = false);
      final l10n = AppLocalizations.of(context)!;
      final details = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.chatResponseFailed(details)),
          backgroundColor: AppTheme.alertRed,
        ),
      );
    }
  }

  void _startNewConversation() {
    setState(() {
      _conversationId = null;
      _messages.clear();
    });
    _messageController.clear();
  }

  void _openLogin() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  void _openRegistration() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const RegistrationScreen()));
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<AppProvider>();
    final canChat = (provider.apiService.authToken?.isNotEmpty ?? false);
    final isConnected = provider.isServerOnline;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFE7F3EA),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: AppTheme.primaryGreen,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.chatTitle,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: isConnected
                              ? const Color(0xFF2E9D65)
                              : const Color(0xFFB88A33),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          isConnected
                              ? l10n.settingsConnOnline
                              : l10n.settingsConnOffline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF69746C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.chatNewConversation,
            onPressed: _isSending ? null : _startNewConversation,
            icon: const Icon(Icons.add_comment_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!canChat)
            _ConnectionNotice(
              message: l10n.chatConnectionRequired,
              onSignIn: _openLogin,
              onRegister: _openRegistration,
            ),
          Expanded(
            child: _messages.isEmpty
                ? _buildWelcome(l10n, canChat)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
                    itemCount: _messages.length + (_isSending ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length) {
                        return const _TypingIndicator();
                      }
                      final message = _messages[index];
                      return _MessageBubble(message: message);
                    },
                  ),
          ),
          _buildComposer(l10n, canChat),
        ],
      ),
    );
  }

  Widget _buildWelcome(AppLocalizations l10n, bool canChat) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF145B44), Color(0xFF247753)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.eco_rounded, size: 32, color: Color(0xFFFFD16C)),
              const SizedBox(height: 18),
              Text(
                l10n.chatWelcomeTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.chatWelcomeBody,
                style: const TextStyle(
                  color: Colors.white,
                  height: 1.45,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.chatTryAsking,
          style: const TextStyle(
            color: Color(0xFF25352B),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        _SuggestionTile(
          icon: Icons.search_rounded,
          text: l10n.chatSuggestionDisease,
          enabled: canChat,
          onTap: () => _sendMessage(l10n.chatSuggestionDisease),
        ),
        _SuggestionTile(
          icon: Icons.terrain_rounded,
          text: l10n.chatSuggestionSoil,
          enabled: canChat,
          onTap: () => _sendMessage(l10n.chatSuggestionSoil),
        ),
        _SuggestionTile(
          icon: Icons.water_drop_outlined,
          text: l10n.chatSuggestionCropCare,
          enabled: canChat,
          onTap: () => _sendMessage(l10n.chatSuggestionCropCare),
        ),
      ],
    );
  }

  Widget _buildComposer(AppLocalizations l10n, bool canChat) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE7ECE8))),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                enabled: canChat && !_isSending,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: l10n.chatInputHint,
                  filled: true,
                  fillColor: const Color(0xFFF4F6F4),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppTheme.primaryGreen),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 48,
              height: 48,
              child: FilledButton(
                onPressed: canChat && !_isSending ? _sendMessage : null,
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: AppTheme.primaryGreen,
                  shape: const CircleBorder(),
                ),
                child: _isSending
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.arrow_upward_rounded, size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final alignment = message.isUser
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;
    final bubbleColor = message.isUser ? AppTheme.primaryGreen : Colors.white;
    final textColor = message.isUser ? Colors.white : const Color(0xFF24332A);

    return Column(
      crossAxisAlignment: alignment,
      children: [
        Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.84,
          ),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(message.isUser ? 18 : 5),
              bottomRight: Radius.circular(message.isUser ? 5 : 18),
            ),
            boxShadow: message.isUser
                ? null
                : const [
                    BoxShadow(
                      color: Color(0x0B18291D),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
          ),
          child: SelectableText(
            message.text,
            style: TextStyle(color: textColor, height: 1.45, fontSize: 14),
          ),
        ),
        if (message.warnings.isNotEmpty)
          ...message.warnings.map(
            (warning) => _MessageMetaCard(
              icon: Icons.warning_amber_rounded,
              color: const Color(0xFF9A5A08),
              text: warning,
            ),
          ),
        if (message.sources.isNotEmpty) _SourcesCard(sources: message.sources),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _SourcesCard extends StatelessWidget {
  const _SourcesCard({required this.sources});

  final List<Map<String, dynamic>> sources;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12, right: 18),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2EB),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book_rounded, size: 16),
              const SizedBox(width: 6),
              Text(
                l10n.chatSources,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...sources.map((source) {
            final name = source['document_name']?.toString() ?? '';
            final page = source['page']?.toString();
            final snippet = source['snippet']?.toString();
            return Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                [
                  if (name.isNotEmpty) name,
                  if (page != null) 'p. $page',
                  if (snippet != null && snippet.isNotEmpty) snippet,
                ].join(' · '),
                style: const TextStyle(
                  color: Color(0xFF4E5E53),
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MessageMetaCard extends StatelessWidget {
  const _MessageMetaCard({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 6, right: 18),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3DC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: color, fontSize: 12, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.icon,
    required this.text,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String text;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(15),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFE4EAE5)),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppTheme.primaryGreen, size: 19),
                const SizedBox(width: 10),
                Expanded(child: Text(text)),
                const Icon(Icons.north_west_rounded, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppTheme.primaryGreen,
          ),
        ),
      ),
    );
  }
}

class _ConnectionNotice extends StatelessWidget {
  const _ConnectionNotice({
    required this.message,
    required this.onSignIn,
    required this.onRegister,
  });

  final String message;
  final VoidCallback onSignIn;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3DC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lock_outline_rounded, color: Color(0xFF9A5A08)),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Color(0xFF70440A),
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              TextButton.icon(
                onPressed: onSignIn,
                icon: const Icon(Icons.login_rounded, size: 18),
                label: Text(AppLocalizations.of(context)!.chatSignIn),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF70440A),
                  visualDensity: VisualDensity.compact,
                ),
              ),
              OutlinedButton.icon(
                onPressed: onRegister,
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: Text(AppLocalizations.of(context)!.chatCreateAccount),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF70440A),
                  side: const BorderSide(color: Color(0xFFB88A33)),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
