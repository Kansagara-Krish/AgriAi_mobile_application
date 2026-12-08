import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../components/agri_confirm_dialog.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import 'login_screen.dart';
import 'main_navigation_shell.dart';
import 'registration_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    this.initialDiagnosisId,
    this.initialDiagnosisLabel,
  });

  final String? initialDiagnosisId;
  final String? initialDiagnosisLabel;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatMessage {
  const _ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    this.sources = const [],
    this.warnings = const [],
    this.animateText = false,
    this.createdAt,
  });

  final String id;
  final String text;
  final bool isUser;
  final List<Map<String, dynamic>> sources;
  final List<String> warnings;
  final bool animateText;
  final DateTime? createdAt;
}

String _formatChatTimeline(DateTime? dt, {bool withDate = false}) {
  if (dt == null) return '';
  final local = dt.toLocal();
  final now = DateTime.now();
  final diff = now.difference(local);

  String relative;
  if (diff.inSeconds < 60) {
    relative = 'Just now';
  } else if (diff.inMinutes < 60) {
    relative = '${diff.inMinutes} min ago';
  } else if (diff.inHours < 24) {
    relative = '${diff.inHours} hr ago';
  } else if (diff.inDays == 1) {
    relative = 'Yesterday';
  } else if (diff.inDays < 7) {
    relative = '${diff.inDays} days ago';
  } else {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    relative =
        '${local.day.toString().padLeft(2, '0')} ${months[local.month - 1]}';
  }

  if (!withDate && diff.inDays < 7) {
    return relative;
  }

  final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minStr = local.minute.toString().padLeft(2, '0');
  final amPm = local.hour >= 12 ? 'PM' : 'AM';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final dateStr =
      '${local.day.toString().padLeft(2, '0')} ${months[local.month - 1]}, $hour12:$minStr $amPm';
  return diff.inDays < 7 ? '$relative · $dateStr' : dateStr;
}

class _SelectedTestRef {
  const _SelectedTestRef({
    required this.sampleId,
    required this.label,
    this.diagnosisType = 'integrated',
    this.imageFilename,
    this.gradcamFilename,
  });

  final String sampleId;
  final String label;
  final String diagnosisType;
  final String? imageFilename;
  final String? gradcamFilename;

  bool get hasImage =>
      (imageFilename != null && imageFilename!.isNotEmpty) ||
      (gradcamFilename != null && gradcamFilename!.isNotEmpty);

  _SelectedTestRef copyWith({String? label}) => _SelectedTestRef(
    sampleId: sampleId,
    label: label ?? this.label,
    diagnosisType: diagnosisType,
    imageFilename: imageFilename,
    gradcamFilename: gradcamFilename,
  );
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _messageFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];

  String? _conversationId;
  final List<_SelectedTestRef> _selectedTests = [];
  final List<String> _attachedImagesBase64 = [];
  final List<Uint8List> _attachedImageBytes = [];
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _messageController.addListener(_onDraftChanged);
    final initId = widget.initialDiagnosisId;
    if (initId != null && initId.trim().isNotEmpty) {
      _selectedTests.add(
        _SelectedTestRef(
          sampleId: initId.trim(),
          label: widget.initialDiagnosisLabel?.trim().isNotEmpty == true
              ? widget.initialDiagnosisLabel!.trim()
              : initId.trim(),
        ),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _messageController.removeListener(_onDraftChanged);
    _messageController.dispose();
    _messageFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onDraftChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeMetrics() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _messageFocusNode.hasFocus) _scrollToLatest();
    });
  }

  Future<void> _pickLeafImageForChat() async {
    if (_attachedImagesBase64.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You can attach up to 5 leaf images per message.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.photo_library_outlined,
                color: AppTheme.primaryGreen,
              ),
              title: const Text('Choose Multiple from Gallery'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(
                Icons.camera_alt_outlined,
                color: AppTheme.primaryGreen,
              ),
              title: const Text('Take a Photo'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    try {
      final picker = ImagePicker();
      if (source == ImageSource.gallery) {
        final pickedList = await picker.pickMultiImage(
          maxWidth: 768,
          maxHeight: 768,
          imageQuality: 82,
        );
        if (pickedList.isEmpty || !mounted) return;
        final remaining = 5 - _attachedImagesBase64.length;
        for (final picked in pickedList.take(remaining)) {
          final bytes = await picked.readAsBytes();
          final b64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';
          if (!mounted) return;
          setState(() {
            _attachedImageBytes.add(bytes);
            _attachedImagesBase64.add(b64);
          });
        }
        if (pickedList.length > remaining && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Attached up to 5 leaf images maximum.'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        final picked = await picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 768,
          maxHeight: 768,
          imageQuality: 82,
        );
        if (picked == null || !mounted) return;
        final bytes = await picked.readAsBytes();
        final b64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        setState(() {
          _attachedImageBytes.add(bytes);
          _attachedImagesBase64.add(b64);
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load selected image(s).')),
      );
    }
  }

  Future<void> _sendMessage([String? suggestion]) async {
    final provider = context.read<AppProvider>();
    final token = provider.apiService.authToken;
    final canChat =
        provider.isServerOnline || (token != null && token.isNotEmpty);
    final text = (suggestion ?? _messageController.text).trim();
    if (text.isEmpty || _isSending || !canChat) return;

    _messageController.clear();
    final pendingImages = List<String>.from(_attachedImagesBase64);
    final userMsgId = 'u_${DateTime.now().microsecondsSinceEpoch}';
    setState(() {
      _messages.add(
        _ChatMessage(
          id: userMsgId,
          text: text,
          isUser: true,
          createdAt: DateTime.now(),
        ),
      );
      _attachedImagesBase64.clear();
      _attachedImageBytes.clear();
      _isSending = true;
    });
    _scrollToLatest();

    try {
      final selectedIds = _selectedTests.map((t) => t.sampleId).toList();
      final response = await provider.apiService.sendChatMessage(
        message: text,
        conversationId: _conversationId,
        diagnosisId: selectedIds.isNotEmpty ? selectedIds.first : null,
        diagnosisIds: selectedIds.isNotEmpty ? selectedIds : null,
        imagesBase64: pendingImages.isNotEmpty ? pendingImages : null,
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
            id: 'b_${DateTime.now().microsecondsSinceEpoch}',
            text: response['answer']?.toString() ?? '',
            isUser: false,
            sources: sources,
            warnings: warnings,
            animateText: true,
            createdAt: DateTime.now(),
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
      _selectedTests.clear();
      _attachedImagesBase64.clear();
      _attachedImageBytes.clear();
    });
    _messageController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FocusScope.of(context).requestFocus(_messageFocusNode);
    });
  }

  Future<void> _loadConversation(
    AppProvider provider,
    String conversationId,
  ) async {
    try {
      final data = await provider.apiService.getChatHistory(conversationId);
      if (!mounted) return;
      final rawMsgs = data['messages'] as List<dynamic>? ?? [];
      final loaded = <_ChatMessage>[];
      for (final item in rawMsgs) {
        if (item is! Map) continue;
        final m = Map<String, dynamic>.from(item);
        final sender = (m['sender'] ?? 'user').toString();
        final isUser = sender == 'user';
        final rawSources = m['sources'];
        final sources = rawSources is List
            ? rawSources
                  .whereType<Map>()
                  .map((s) => Map<String, dynamic>.from(s))
                  .toList()
            : <Map<String, dynamic>>[];
        final rawWarnings = m['warnings'];
        final warnings = rawWarnings is List
            ? rawWarnings.map((w) => w.toString()).toList()
            : <String>[];
        loaded.add(
          _ChatMessage(
            id: 'hist_${m['id'] ?? loaded.length}',
            text: (m['message'] ?? '').toString(),
            isUser: isUser,
            sources: sources,
            warnings: warnings,
            animateText: false,
            createdAt: DateTime.tryParse((m['created_at'] ?? '').toString()),
          ),
        );
      }
      setState(() {
        _conversationId = conversationId;
        _messages
          ..clear()
          ..addAll(loaded);
      });
      _scrollToLatest();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not load chat: $e'),
          backgroundColor: AppTheme.alertRed,
        ),
      );
    }
  }

  Future<void> _openPreviousChatsSheet(AppProvider provider) async {
    List<Map<String, dynamic>> conversations = [];
    String? loadError;
    try {
      conversations = await provider.apiService.getChatConversations();
    } catch (e) {
      loadError = e.toString().replaceFirst('Exception: ', '');
    }
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.70,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.forum_outlined,
                            color: AppTheme.primaryGreen,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Previous Chats',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Refresh chats',
                            icon: const Icon(Icons.refresh_rounded, size: 20),
                            onPressed: () async {
                              try {
                                final fresh = await provider.apiService
                                    .getChatConversations();
                                if (ctx.mounted) {
                                  setSheetState(() {
                                    conversations = fresh;
                                    loadError = null;
                                  });
                                }
                              } catch (e) {
                                if (ctx.mounted) {
                                  setSheetState(() => loadError = '$e');
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (loadError != null)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          loadError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppTheme.alertRed),
                        ),
                      )
                    else if (conversations.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No saved chats yet. Start asking a question to save your conversation.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          itemCount: conversations.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1, indent: 68),
                          itemBuilder: (_, index) {
                            final conv = conversations[index];
                            final convId = (conv['conversation_id'] ?? '')
                                .toString();
                            final title = (conv['title'] ?? 'AgriAI Chat')
                                .toString();
                            final lang = (conv['detected_language'] ?? 'en')
                                .toString()
                                .toUpperCase();
                            final msgCount = conv['message_count'] ?? 0;
                            final preview = (conv['last_message'] ?? '')
                                .toString();
                            final timeline = _formatChatTimeline(
                              DateTime.tryParse(
                                (conv['updated_at'] ?? conv['created_at'] ?? '')
                                    .toString(),
                              ),
                              withDate: true,
                            );
                            final isActive = convId == _conversationId;

                            return ListTile(
                              selected: isActive,
                              selectedTileColor: const Color(0xFFEAF4EC),
                              leading: CircleAvatar(
                                backgroundColor: isActive
                                    ? AppTheme.primaryGreen
                                    : const Color(0xFFE7F3EA),
                                child: Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  color: isActive
                                      ? Colors.white
                                      : AppTheme.primaryGreen,
                                  size: 19,
                                ),
                              ),
                              title: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                '${timeline.isNotEmpty ? '$timeline · ' : ''}$lang · $msgCount msgs${preview.isNotEmpty ? '\n$preview' : ''}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Rename chat',
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 19,
                                      color: Color(0xFF4F6255),
                                    ),
                                    onPressed: () async {
                                      final ctrl = TextEditingController(
                                        text: title,
                                      );
                                      final newTitle = await showDialog<String>(
                                        context: ctx,
                                        builder: (dCtx) => AlertDialog(
                                          title: const Text('Rename Chat'),
                                          content: TextField(
                                            controller: ctrl,
                                            autofocus: true,
                                            maxLength: 200,
                                            decoration: const InputDecoration(
                                              hintText:
                                                  'e.g. Guava Rust Discussion',
                                              border: OutlineInputBorder(),
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.of(dCtx).pop(),
                                              child: const Text('Cancel'),
                                            ),
                                            FilledButton(
                                              onPressed: () =>
                                                  Navigator.of(dCtx)
                                                      .pop(ctrl.text.trim()),
                                              child: const Text('Save'),
                                            ),
                                          ],
                                        ),
                                      );
                                      ctrl.dispose();
                                      if (newTitle != null &&
                                          newTitle.isNotEmpty) {
                                        final updated = await provider
                                            .apiService
                                            .renameChatConversation(
                                              convId,
                                              newTitle,
                                            );
                                        if (updated != null && ctx.mounted) {
                                          setSheetState(() {
                                            conversations[index] = {
                                              ...conv,
                                              'title': updated['title'],
                                            };
                                          });
                                        }
                                      }
                                    },
                                  ),
                                  IconButton(
                                    tooltip: 'Delete chat',
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                      color: AppTheme.alertRed,
                                    ),
                                    onPressed: () async {
                                      final confirmed =
                                          await AgriConfirmDialog.show(
                                            ctx,
                                            title: 'Delete Chat?',
                                            message:
                                                'Delete "$title" permanently? This cannot be undone.',
                                            confirmLabel: 'Delete',
                                            cancelLabel: 'Cancel',
                                            icon: Icons.delete_outline_rounded,
                                            isDestructive: true,
                                          );
                                      if (!confirmed) return;
                                      final ok = await provider.apiService
                                          .deleteChatConversation(convId);
                                      if (ok) {
                                        if (ctx.mounted) {
                                          setSheetState(() {
                                            conversations.removeAt(index);
                                          });
                                        }
                                        if (mounted &&
                                            _conversationId == convId) {
                                          _startNewConversation();
                                        }
                                      }
                                    },
                                  ),
                                ],
                              ),
                              onTap: () async {
                                Navigator.of(ctx).pop();
                                await _loadConversation(provider, convId);
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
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
    final isConnected = provider.isServerOnline;
    final canChat =
        isConnected || (provider.apiService.authToken?.isNotEmpty ?? false);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppTheme.isDark(context)
          ? const Color(0xFF121813)
          : const Color(0xFFF6F8F5),
      body: Column(
        children: [
          _buildTopHeader(context, l10n, provider, isConnected),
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
                        return const _TypingIndicator(
                          key: ValueKey('typing_indicator'),
                        );
                      }
                      final message = _messages[index];
                      return _MessageBubble(
                        key: ValueKey(message.id),
                        message: message,
                        onTextProgress: _scrollToLatest,
                      );
                    },
                  ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _buildLinkedReportBar(provider),
          ),
          _buildComposer(l10n, canChat),
        ],
      ),
    );
  }

  Widget _buildTopHeader(
    BuildContext context,
    AppLocalizations l10n,
    AppProvider provider,
    bool isConnected,
  ) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.deepGreen,
        boxShadow: [
          BoxShadow(
            color: Color(0x1A105B38),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Row(
            children: [
              // Back to Dashboard button
              Tooltip(
                message: l10n.navHome,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      provider.setNavIndex(0);
                      if (MainNavigationShell.switchGlobalTab(0) &&
                          Navigator.of(context).canPop()) {
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst);
                      } else {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) =>
                                const MainNavigationShell(initialIndex: 0),
                          ),
                          (route) => false,
                        );
                      }
                    },
                    child: const SizedBox(
                      width: 42,
                      height: 42,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Glowing AI Avatar with live dot
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.26),
                          Colors.white.withValues(alpha: 0.10),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.30),
                      ),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFFE7F9EE),
                      size: 19,
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: isConnected
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFFFBBF24),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.deepGreen, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 9),
              // Title & tappable status pill
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.chatTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => provider.checkConnection(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: isConnected
                              ? Colors.white.withValues(alpha: 0.14)
                              : const Color(0xFFF59E0B).withValues(alpha: 0.24),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isConnected
                                  ? Icons.verified_rounded
                                  : Icons.cloud_off_rounded,
                              size: 12,
                              color: isConnected
                                  ? const Color(0xFFA7F3D0)
                                  : const Color(0xFFFDE68A),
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
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFECFDF5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              // Previous Chats button
              Tooltip(
                message: 'Previous chats',
                child: Material(
                  color: Colors.white.withValues(
                    alpha: _isSending ? 0.08 : 0.16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _isSending
                        ? null
                        : () => _openPreviousChatsSheet(provider),
                    child: SizedBox(
                      width: 42,
                      height: 42,
                      child: Icon(
                        Icons.history_rounded,
                        color: _isSending
                            ? Colors.white.withValues(alpha: 0.45)
                            : Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // New Conversation button
              Tooltip(
                message: l10n.chatNewConversation,
                child: Material(
                  color: Colors.white.withValues(
                    alpha: _isSending ? 0.08 : 0.16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _isSending ? null : _startNewConversation,
                    child: SizedBox(
                      width: 42,
                      height: 42,
                      child: Icon(
                        Icons.add_comment_rounded,
                        color: _isSending
                            ? Colors.white.withValues(alpha: 0.45)
                            : Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecordThumbnail(
    AppProvider provider, {
    required String? imageFilename,
    required String? gradcamFilename,
    required String diagnosisType,
    required bool isSelected,
    double size = 44,
    double radius = 10,
  }) {
    final preferredFile = (imageFilename != null && imageFilename.isNotEmpty)
        ? imageFilename
        : gradcamFilename;
    final fallbackIcon = Icon(
      diagnosisType == 'soil_only'
          ? Icons.terrain_outlined
          : diagnosisType == 'leaf_only'
          ? Icons.eco_outlined
          : Icons.hub_outlined,
      color: isSelected ? Colors.white : AppTheme.primaryGreen,
      size: size * 0.48,
    );

    if (preferredFile == null || preferredFile.isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryGreen : const Color(0xFFE7F3EA),
          borderRadius: BorderRadius.circular(radius),
        ),
        alignment: Alignment.center,
        child: fallbackIcon,
      );
    }

    final url = provider.apiService.getAbsoluteAssetUrl(
      '/uploads/$preferredFile',
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: isSelected ? AppTheme.primaryGreen : const Color(0xFFD5E5D7),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((radius - 1).clamp(2, radius)),
        child: Image.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            color: isSelected ? AppTheme.primaryGreen : const Color(0xFFE7F3EA),
            alignment: Alignment.center,
            child: fallbackIcon,
          ),
        ),
      ),
    );
  }

  Future<void> _pickDiagnosisContext(AppProvider provider) async {
    if (provider.history.isEmpty) {
      await provider.fetchHistory();
    }
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final records = provider.history;
            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.70,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.assignment_turned_in_outlined,
                            color: AppTheme.primaryGreen,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Select Test Records (up to 5)',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Pick 1 to analyze or 2+ to compare',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Refresh records',
                            icon: const Icon(Icons.refresh_rounded, size: 20),
                            onPressed: () async {
                              await provider.fetchHistory();
                              if (ctx.mounted) setSheetState(() {});
                            },
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.primaryGreen,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: Text(
                              _selectedTests.isEmpty
                                  ? 'Done'
                                  : 'Done (${_selectedTests.length})',
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (records.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No past leaf or soil tests found yet. Run a Leaf Vision or Soil Health scan first.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          itemCount: records.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1, indent: 68),
                          itemBuilder: (_, index) {
                            final r = records[index];
                            final selectedIndex = _selectedTests.indexWhere(
                              (t) => t.sampleId == r.sampleId,
                            );
                            final isSelected = selectedIndex >= 0;
                            final summaryParts = <String>[
                              r.crop,
                              if (r.leafDisease != null) r.leafDisease!,
                              if (r.soilStatus != null) 'Soil: ${r.soilStatus}',
                            ];
                            final hasCustom =
                                r.customName != null &&
                                r.customName!.trim().isNotEmpty;
                            final displayTitle = hasCustom
                                ? r.customName!.trim()
                                : summaryParts.join(' · ');
                            final label = hasCustom
                                ? '${r.customName!.trim()} (${r.crop})'
                                : '${summaryParts.join(' · ')} (${r.sampleId})';
                            return ListTile(
                              selected: isSelected,
                              selectedTileColor: const Color(0xFFEAF4EC),
                              leading: _buildRecordThumbnail(
                                provider,
                                imageFilename: r.imageFilename,
                                gradcamFilename: r.gradcamFilename,
                                diagnosisType: r.diagnosisType,
                                isSelected: isSelected,
                                size: 46,
                              ),
                              title: Text(
                                displayTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                '${hasCustom ? '${summaryParts.join(' · ')} · ' : ''}${r.sampleId} · ${r.diagnosisType}${r.overallRiskLevel != null ? ' · Risk: ${r.overallRiskLevel}' : ''}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Rename test',
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 19,
                                      color: Color(0xFF4F6255),
                                    ),
                                    onPressed: () async {
                                      final ctrl = TextEditingController(
                                        text: r.customName ?? '',
                                      );
                                      final newName = await showDialog<String>(
                                        context: ctx,
                                        builder: (dCtx) => AlertDialog(
                                          title: const Text(
                                            'Rename Test Record',
                                          ),
                                          content: TextField(
                                            controller: ctrl,
                                            autofocus: true,
                                            maxLength: 120,
                                            decoration: const InputDecoration(
                                              hintText: 'e.g. Plot 2 Soil / Guava Leaf',
                                              border: OutlineInputBorder(),
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.of(dCtx).pop(),
                                              child: const Text('Cancel'),
                                            ),
                                            FilledButton(
                                              onPressed: () =>
                                                  Navigator.of(dCtx)
                                                      .pop(ctrl.text.trim()),
                                              child: const Text('Save'),
                                            ),
                                          ],
                                        ),
                                      );
                                      ctrl.dispose();
                                      if (newName != null) {
                                        final updated = await provider
                                            .renameRecord(r.sampleId, newName);
                                        if (updated != null && mounted) {
                                          if (ctx.mounted) setSheetState(() {});
                                          if (selectedIndex >= 0) {
                                            setState(() {
                                              final updatedLabel =
                                                  (updated.customName != null &&
                                                      updated.customName!
                                                          .trim()
                                                          .isNotEmpty)
                                                  ? '${updated.customName!.trim()} (${updated.crop})'
                                                  : '${summaryParts.join(' · ')} (${updated.sampleId})';
                                              _selectedTests[selectedIndex] =
                                                  _selectedTests[selectedIndex]
                                                      .copyWith(
                                                        label: updatedLabel,
                                                      );
                                            });
                                          }
                                        }
                                      }
                                    },
                                  ),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: AppTheme.primaryGreen,
                                    )
                                  else
                                    const Icon(
                                      Icons.add_circle_outline_rounded,
                                      color: Color(0xFF69746C),
                                    ),
                                ],
                              ),
                              onTap: () {
                                setState(() {
                                  if (isSelected) {
                                    _selectedTests.removeAt(selectedIndex);
                                  } else if (_selectedTests.length < 5) {
                                    _selectedTests.add(
                                      _SelectedTestRef(
                                        sampleId: r.sampleId,
                                        label: label,
                                        diagnosisType: r.diagnosisType,
                                        imageFilename: r.imageFilename,
                                        gradcamFilename: r.gradcamFilename,
                                      ),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'You can select up to 5 test records at once.',
                                        ),
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                });
                                setSheetState(() {});
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLinkedReportBar(AppProvider provider) {
    final hasLinked = _selectedTests.isNotEmpty;
    final hasDirectImages = _attachedImageBytes.isNotEmpty;
    if (!hasLinked && !hasDirectImages) return const SizedBox.shrink();

    final hasMultiple = _selectedTests.length >= 2;
    final hasImage = hasDirectImages || _selectedTests.any((t) => t.hasImage);
    final quickQuestions = <String>[
      if (hasMultiple) 'Compare the selected test cases in detail',
      if (hasImage) 'Analyze the attached leaf image and visible symptoms',
      if (hasLinked) 'Explain this report',
      if (hasLinked) 'What treatment or fertilizer should I use?',
      if (hasLinked) 'Why is this confidence or risk level shown?',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      color: AppTheme.surfaceTint(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasDirectImages) ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_attachedImageBytes.length, (idx) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8, bottom: 6),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.memory(
                            _attachedImageBytes[idx],
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: -4,
                          right: -4,
                          child: InkWell(
                            onTap: () => setState(() {
                              _attachedImageBytes.removeAt(idx);
                              _attachedImagesBase64.removeAt(idx);
                            }),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: Colors.black87,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
          Row(
            children: [
              Icon(
                hasLinked
                    ? Icons.assignment_turned_in_rounded
                    : Icons.assignment_outlined,
                size: 16,
                color: AppTheme.accentOnSurface(context),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  hasLinked
                      ? '${_selectedTests.length} test${_selectedTests.length > 1 ? 's' : ''} attached'
                      : '${_attachedImageBytes.length} photo${_attachedImageBytes.length == 1 ? '' : 's'} attached',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.accentOnSurface(context),
                  ),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => _pickDiagnosisContext(provider),
                child: Text(
                  hasLinked ? 'Add / Change' : 'Select Test',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              if (hasLinked)
                IconButton(
                  icon: const Icon(Icons.close, size: 16),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Clear linked reports',
                  onPressed: () => setState(() => _selectedTests.clear()),
                ),
            ],
          ),
          if (hasLinked || hasDirectImages) ...[
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _selectedTests.map((t) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(5, 4, 6, 4),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceCard(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.borderColor(context)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildRecordThumbnail(
                            provider,
                            imageFilename: t.imageFilename,
                            gradcamFilename: t.gradcamFilename,
                            diagnosisType: t.diagnosisType,
                            isSelected: false,
                            size: 24,
                            radius: 6,
                          ),
                          const SizedBox(width: 6),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 165),
                            child: Text(
                              t.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary(context),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: 'Remove selected test',
                            onPressed: () => setState(
                              () => _selectedTests.removeWhere(
                                (item) => item.sampleId == t.sampleId,
                              ),
                            ),
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints.tightFor(
                              width: 40,
                              height: 40,
                            ),
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: AppTheme.textSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: quickQuestions.map((q) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      label: Text(
                        q,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary(context),
                        ),
                      ),
                      backgroundColor: AppTheme.surfaceCard(context),
                      side: BorderSide(color: AppTheme.borderColor(context)),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      visualDensity: VisualDensity.compact,
                      onPressed: _isSending ? null : () => _sendMessage(q),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWelcome(AppLocalizations l10n, bool canChat) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFF0F8F1), Color(0xFFE5F2E8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFD8E9DB)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFD9EDDD),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.eco_rounded,
                  size: 21,
                  color: AppTheme.primaryGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.chatWelcomeTitle,
                      style: const TextStyle(
                        color: AppTheme.primaryDarkGreen,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.chatWelcomeBody,
                      style: TextStyle(
                        color: AppTheme.textSecondary(context),
                        height: 1.35,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.chatTryAsking,
          style: const TextStyle(
            color: AppTheme.primaryText,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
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
    final canSend =
        canChat && !_isSending && _messageController.text.trim().isNotEmpty;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        decoration: BoxDecoration(
          color: AppTheme.isDark(context)
              ? const Color(0xFF121813)
              : const Color(0xFFF6F8F5),
          border: Border(top: BorderSide(color: AppTheme.borderColor(context))),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              width: 48,
              height: 48,
              child: IconButton(
                tooltip: 'Add a test record or crop photo',
                onPressed: canChat && !_isSending
                    ? () => _showAttachmentOptions(context.read<AppProvider>())
                    : null,
                style: IconButton.styleFrom(
                  backgroundColor:
                      _selectedTests.isNotEmpty ||
                          _attachedImagesBase64.isNotEmpty
                      ? AppTheme.primaryGreen.withValues(alpha: 0.18)
                      : AppTheme.surfaceElevated(context),
                  foregroundColor: AppTheme.accentOnSurface(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Icon(
                    _selectedTests.isNotEmpty
                        ? Icons.assignment_turned_in_rounded
                        : Icons.add_rounded,
                    key: ValueKey(_selectedTests.isNotEmpty),
                    size: 22,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _messageController,
                focusNode: _messageFocusNode,
                enabled: canChat && !_isSending,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: l10n.chatInputHint,
                  filled: true,
                  fillColor: AppTheme.surfaceElevated(context),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: const BorderSide(
                      color: AppTheme.primaryGreen,
                      width: 1.2,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 48,
              height: 48,
              child: Tooltip(
                message: 'Send message',
                child: FilledButton(
                  onPressed: canSend ? _sendMessage : null,
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: AppTheme.primaryGreen,
                    disabledBackgroundColor: AppTheme.surfaceElevated(context),
                    disabledForegroundColor: AppTheme.textSecondary(context),
                    shape: const CircleBorder(),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, animation) => ScaleTransition(
                      scale: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                    child: _isSending
                        ? const SizedBox(
                            key: ValueKey('sending_spinner'),
                            width: 19,
                            height: 19,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.send_rounded,
                            key: ValueKey('send_arrow'),
                            size: 22,
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAttachmentOptions(AppProvider provider) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(8, 2, 8, 8),
                  child: Text(
                    'Add context to your chat',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              ListTile(
                minLeadingWidth: 36,
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE7F3EA),
                  child: Icon(
                    Icons.assignment_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                title: const Text('Previous test record'),
                subtitle: const Text('Ask about soil or crop results'),
                onTap: () => Navigator.of(context).pop('record'),
              ),
              ListTile(
                minLeadingWidth: 36,
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE7F3EA),
                  child: Icon(
                    Icons.add_a_photo_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                title: const Text('Crop photo'),
                subtitle: const Text('Choose from gallery or take a photo'),
                onTap: () => Navigator.of(context).pop('photo'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'record') {
      await _pickDiagnosisContext(provider);
    } else if (action == 'photo') {
      await _pickLeafImageForChat();
    }
  }
}

class _MessageBubble extends StatefulWidget {
  const _MessageBubble({super.key, required this.message, this.onTextProgress});

  final _ChatMessage message;
  final VoidCallback? onTextProgress;

  @override
  State<_MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<_MessageBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;
  late final Animation<Offset> _slideAnim;
  bool _streamDone = false;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _streamDone = widget.message.isUser || !widget.message.animateText;
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    final curved = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );
    _fadeAnim = curved;
    _scaleAnim = Tween<double>(begin: 0.94, end: 1.0).animate(curved);
    _slideAnim = Tween<Offset>(
      begin: Offset(widget.message.isUser ? 0.06 : -0.04, 0.16),
      end: Offset.zero,
    ).animate(curved);
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final alignment = message.isUser
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;
    final bubbleColor = message.isUser
        ? AppTheme.primaryGreen
        : AppTheme.surfaceCard(context);
    final textColor = message.isUser
        ? Colors.white
        : AppTheme.textPrimary(context);
    final isLongAnswer = !message.isUser && message.text.length > 600;
    final localeCode =
        (AppLocalizations.of(context)?.localeName ?? 'en').split('_').first;
    final expandLabel = _isExpanded
        ? switch (localeCode) {
            'hi' => 'कम दिखाएँ',
            'gu' => 'ઓછું બતાવો',
            _ => 'Show less',
          }
        : switch (localeCode) {
            'hi' => 'और पढ़ें',
            'gu' => 'વધુ વાંચો',
            _ => 'Show more',
          };

    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: ScaleTransition(
          scale: _scaleAnim,
          alignment: message.isUser
              ? Alignment.bottomRight
              : Alignment.bottomLeft,
          child: Column(
            crossAxisAlignment: alignment,
            children: [
              if (!message.isUser)
                Padding(
                  padding: const EdgeInsets.only(left: 2, bottom: 5),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 23,
                        height: 23,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE3F1E6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.eco_rounded,
                          size: 14,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'AgriAI',
                        style: TextStyle(
                          color: AppTheme.primaryDarkGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.84,
                ),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(message.isUser ? 18 : 5),
                    bottomRight: Radius.circular(message.isUser ? 5 : 18),
                  ),
                  boxShadow: message.isUser
                      ? const [
                          BoxShadow(
                            color: Color(0x18145B44),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ]
                      : const [
                          BoxShadow(
                            color: Color(0x0B18291D),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                  border: message.isUser
                      ? null
                      : Border.all(color: AppTheme.borderColor(context)),
                ),
                child: message.isUser
                    ? SelectableText(
                        message.text,
                        style: TextStyle(
                          color: textColor,
                          height: 1.45,
                          fontSize: 14,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedSize(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.topCenter,
                            child: isLongAnswer && _streamDone && !_isExpanded
                                ? SizedBox(
                                    height: 156,
                                    child: SingleChildScrollView(
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      child: _StreamingMarkdownText(
                                        text: message.text,
                                        animate: false,
                                        textColor: textColor,
                                      ),
                                    ),
                                  )
                                : _StreamingMarkdownText(
                                    text: message.text,
                                    animate:
                                        message.animateText && !_streamDone,
                                    textColor: textColor,
                                    onProgress: widget.onTextProgress,
                                    onCompleted: () {
                                      if (mounted && !_streamDone) {
                                        setState(() => _streamDone = true);
                                        widget.onTextProgress?.call();
                                      }
                                    },
                                  ),
                          ),
                          if (isLongAnswer && _streamDone)
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton.icon(
                                onPressed: () => setState(
                                  () => _isExpanded = !_isExpanded,
                                ),
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(48, 40),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                                icon: Icon(
                                  _isExpanded
                                      ? Icons.expand_less_rounded
                                      : Icons.expand_more_rounded,
                                  size: 20,
                                ),
                                label: Text(expandLabel),
                              ),
                            ),
                        ],
                      ),
              ),
              if (message.createdAt != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6, left: 4, right: 4),
                  child: Text(
                    _formatChatTimeline(message.createdAt, withDate: true),
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF75857A),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              if (message.warnings.isNotEmpty || message.sources.isNotEmpty)
                AnimatedOpacity(
                  opacity: _streamDone ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOut,
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    child: _streamDone
                        ? Column(
                            crossAxisAlignment: alignment,
                            children: [
                              if (message.warnings.isNotEmpty)
                                ...message.warnings.map(
                                  (warning) => _MessageMetaCard(
                                    icon: Icons.warning_amber_rounded,
                                    color: const Color(0xFF9A5A08),
                                    text: warning,
                                  ),
                                ),
                              if (message.sources.isNotEmpty)
                                _SourcesCard(sources: message.sources),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreamingMarkdownText extends StatefulWidget {
  const _StreamingMarkdownText({
    required this.text,
    required this.animate,
    required this.textColor,
    this.onProgress,
    this.onCompleted,
  });

  final String text;
  final bool animate;
  final Color textColor;
  final VoidCallback? onProgress;
  final VoidCallback? onCompleted;

  @override
  State<_StreamingMarkdownText> createState() => _StreamingMarkdownTextState();
}

class _StreamingMarkdownTextState extends State<_StreamingMarkdownText> {
  Timer? _timer;
  late List<String> _tokens;
  int _visibleCount = 0;

  @override
  void initState() {
    super.initState();
    _initStream();
  }

  void _initStream() {
    _timer?.cancel();
    if (!widget.animate || widget.text.isEmpty) {
      _tokens = [widget.text];
      _visibleCount = 1;
      return;
    }

    // Split by whitespace boundaries while preserving spaces/newlines and
    // keeping Gujarati/Hindi/emoji characters intact.
    _tokens = RegExp(r'\S+\s*')
        .allMatches(widget.text)
        .map((m) => m.group(0)!)
        .toList();
    if (_tokens.isEmpty) {
      _tokens = [widget.text];
      _visibleCount = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onCompleted?.call();
      });
      return;
    }

    _visibleCount = 1;
    final total = _tokens.length;
    // Adaptive step so short replies feel crisp and long replies finish in ~1.5-3.2s
    final wordsPerTick = total > 140
        ? 3
        : total > 60
        ? 2
        : 1;
    final tickMs = total > 80 ? 28 : 36;

    _timer = Timer.periodic(Duration(milliseconds: tickMs), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_visibleCount >= _tokens.length) {
        timer.cancel();
        widget.onCompleted?.call();
        return;
      }
      setState(() {
        _visibleCount = math.min(_tokens.length, _visibleCount + wordsPerTick);
      });
      if (_visibleCount % 4 == 0 || _visibleCount >= _tokens.length) {
        widget.onProgress?.call();
      }
      if (_visibleCount >= _tokens.length) {
        timer.cancel();
        widget.onCompleted?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isStreaming = _visibleCount < _tokens.length;
    final currentText = isStreaming
        ? '${_tokens.take(_visibleCount).join()}▍'
        : widget.text;

    return MarkdownBody(
      data: currentText,
      selectable: !isStreaming,
      styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
        p: TextStyle(color: widget.textColor, height: 1.45, fontSize: 14),
        strong: TextStyle(color: widget.textColor, fontWeight: FontWeight.w700),
        listBullet: TextStyle(color: widget.textColor, fontSize: 14),
        h1: TextStyle(
          color: widget.textColor,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        h2: TextStyle(
          color: widget.textColor,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        h3: TextStyle(
          color: widget.textColor,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SourcesCard extends StatelessWidget {
  const _SourcesCard({required this.sources});

  final List<Map<String, dynamic>> sources;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final seen = <String>{};
    final citations = <String>[];
    for (final source in sources) {
      final name = source['document_name']?.toString().trim() ?? '';
      final page = source['page']?.toString().trim();
      final label = [
        if (name.isNotEmpty) name,
        if (page != null && page.isNotEmpty) 'Page $page',
      ].join(' · ');
      if (label.isNotEmpty && seen.add(label)) {
        citations.add(label);
      }
    }
    if (citations.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12, right: 18),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceTint(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.menu_book_rounded,
                size: 16,
                color: AppTheme.accentOnSurface(context),
              ),
              const SizedBox(width: 6),
              Text(
                l10n.chatSources,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: citations.map((citation) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceCard(context),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.borderColor(context)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.description_outlined,
                      size: 13,
                      color: AppTheme.accentOnSurface(context),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        citation,
                        style: TextStyle(
                          color: AppTheme.textPrimary(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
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
      padding: const EdgeInsets.only(bottom: 7),
      child: Material(
        color: AppTheme.surfaceCard(context),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.borderColor(context)),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceTint(context),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    icon,
                    color: AppTheme.accentOnSurface(context),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: AppTheme.textPrimary(context),
                      fontSize: 13.5,
                      height: 1.3,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 17,
                  color: AppTheme.textSecondary(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator({super.key});

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, enter, child) {
        return Opacity(
          opacity: enter,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - enter)),
            child: child,
          ),
        );
      },
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard(context),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(5),
              bottomRight: Radius.circular(18),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0B18291D),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;
              final pulse = 0.88 + 0.12 * math.sin(t * 2 * math.pi);
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.scale(
                    scale: pulse,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceTint(context),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryGreen.withValues(
                              alpha:
                                  0.12 + 0.14 * math.sin(t * 2 * math.pi).abs(),
                            ),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 14,
                        color: AppTheme.accentOnSurface(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (i) {
                      final phase = (t * 2 * math.pi) - (i * 0.9);
                      final wave = math.sin(phase);
                      final dy = wave > 0 ? -4.5 * wave : 0.0;
                      final dotOpacity = 0.35 + 0.65 * ((wave + 1) / 2);
                      return Padding(
                        padding: EdgeInsets.only(right: i < 2 ? 5 : 0),
                        child: Transform.translate(
                          offset: Offset(0, dy),
                          child: Opacity(
                            opacity: dotOpacity,
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppTheme.darkAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(width: 10),
                  Opacity(
                    opacity: 0.65 + 0.35 * math.sin(t * 2 * math.pi).abs(),
                    child: Text(
                      AppLocalizations.of(context)!.chatThinking,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                  ),
                ],
              );
            },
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
