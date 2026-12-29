import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../components/agri_confirm_dialog.dart';
import '../components/animated_page_content.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../services/speech_locale.dart';
import 'login_screen.dart';
import 'main_navigation_shell.dart';
import 'notes_screen.dart';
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
    this.photoBytes = const [],
  });

  final String id;
  final String text;
  final bool isUser;
  final List<Map<String, dynamic>> sources;
  final List<String> warnings;
  final bool animateText;
  final DateTime? createdAt;
  final List<Uint8List> photoBytes;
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
  static final SpeechToText _speechRecognizer = SpeechToText();
  static _ChatScreenState? _activeVoiceInputState;
  static bool _speechServiceInitialized = false;
  static String? _retainedConversationId;
  static String _retainedDraft = '';
  static List<_ChatMessage> _retainedMessages = [];
  static List<_SelectedTestRef> _retainedTests = [];
  static bool _hasRetainedSession = false;

  final TextEditingController _messageController = TextEditingController();
  final FocusNode _messageFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _followLatestMessage = true;

  String? _conversationId;
  final List<_SelectedTestRef> _selectedTests = [];
  final List<String> _attachedImagesBase64 = [];
  final List<Uint8List> _attachedImageBytes = [];
  bool _isSending = false;
  bool _showTestDetails = false;
  bool _isListening = false;
  double _speechLevel = 0;
  String _speechPrefix = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.initialDiagnosisId == null && _hasRetainedSession) {
      _conversationId = _retainedConversationId;
      _messages.addAll(_retainedMessages);
      _selectedTests.addAll(_retainedTests);
      _messageController.text = _retainedDraft;
    }
    _messageController.addListener(_onDraftChanged);
    _messageFocusNode.addListener(_onComposerFocusChanged);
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
      _retainCurrentChat();
    }
  }

  @override
  void dispose() {
    if (_isListening) {
      _speechRecognizer.stop();
      if (identical(_activeVoiceInputState, this)) {
        _activeVoiceInputState = null;
      }
    }
    WidgetsBinding.instance.removeObserver(this);
    _messageController.removeListener(_onDraftChanged);
    _messageFocusNode.removeListener(_onComposerFocusChanged);
    _messageController.dispose();
    _messageFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onDraftChanged() {
    if (mounted) {
      setState(() {
        if (_messageController.text.isNotEmpty) _showTestDetails = false;
      });
      _retainCurrentChat();
    }
  }

  void _onComposerFocusChanged() {
    if (mounted) setState(() {});
  }

  String _chatTitle() {
    final firstQuestion = _messages
        .cast<_ChatMessage?>()
        .firstWhere((message) => message?.isUser == true, orElse: () => null)
        ?.text;
    final source = (firstQuestion ?? _messageController.text)
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (source.isEmpty) return '';
    return source.length > 38
        ? '${source.substring(0, 38).trimRight()}…'
        : source;
  }

  Future<void> _toggleVoiceInput() async {
    if (_isListening) {
      await _speechRecognizer.stop();
      _finishVoiceInput();
      return;
    }
    if (_isSending) return;

    setState(() {
      _isListening = true;
      _speechLevel = 0;
      _speechPrefix = _messageController.text.trimRight();
      _showTestDetails = false;
    });
    _activeVoiceInputState = this;

    try {
      if (!_speechServiceInitialized) {
        _speechServiceInitialized = await _speechRecognizer.initialize(
          onStatus: (status) =>
              _activeVoiceInputState?._handleSpeechStatus(status),
          onError: (error) => _activeVoiceInputState?._handleSpeechError(error),
        );
      }
      if (!_speechServiceInitialized) {
        _finishVoiceInput(showError: true);
        return;
      }

      final localeId = await _preferredSpeechLocale();
      if (!mounted || !_isListening) return;
      await _playVoiceCue(starting: true);
      await _speechRecognizer.listen(
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: false,
          listenMode: ListenMode.dictation,
          pauseFor: const Duration(seconds: 3),
          listenFor: const Duration(seconds: 90),
          localeId: localeId,
        ),
        onResult: (result) {
          if (!mounted || result.recognizedWords.trim().isEmpty) return;
          final recognized = result.recognizedWords.trim();
          final prefix = _speechPrefix;
          final fullText = prefix.isEmpty ? recognized : '$prefix $recognized';
          _messageController.value = TextEditingValue(
            text: fullText,
            selection: TextSelection.collapsed(offset: fullText.length),
          );
        },
        onSoundLevelChange: (level) {
          if (!mounted) return;
          setState(() => _speechLevel = ((level + 60) / 60).clamp(0.0, 1.0));
        },
      );
      if (mounted && !_speechRecognizer.isListening) _finishVoiceInput();
    } catch (_) {
      _finishVoiceInput(showError: true);
    }
  }

  Future<String> _preferredSpeechLocale() async {
    final languageCode = context.read<AppProvider>().currentLocale.languageCode;
    try {
      final locales = await _speechRecognizer.locales();
      return speechLocaleIdForLanguage(
        languageCode,
        locales.map((locale) => locale.localeId),
      );
    } catch (_) {
      // Keep using the app language if querying installed recognizer locales fails.
    }
    return speechLocaleIdForLanguage(languageCode, const []);
  }

  void _handleSpeechStatus(String status) {
    if (status == SpeechToText.doneStatus ||
        status == SpeechToText.notListeningStatus) {
      _finishVoiceInput();
    }
  }

  void _handleSpeechError(SpeechRecognitionError error) {
    final expectedSilence = const {
      'error_no_match',
      'error_speech_timeout',
    }.contains(error.errorMsg.toLowerCase());
    _finishVoiceInput(showError: !expectedSilence);
  }

  void _finishVoiceInput({bool showError = false}) {
    if (!mounted || !_isListening) return;
    setState(() {
      _isListening = false;
      _speechLevel = 0;
    });
    if (identical(_activeVoiceInputState, this)) {
      _activeVoiceInputState = null;
    }
    _playVoiceCue(starting: false);
    if (showError) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Voice input could not start. Check microphone permission and speech recognition on this device.',
          ),
        ),
      );
    }
  }

  Future<void> _playVoiceCue({required bool starting}) async {
    // Android speech services provide distinct native start and stop cues.
    // iOS and web use Flutter's two separate system tones.
    if (defaultTargetPlatform == TargetPlatform.android) return;
    try {
      await SystemSound.play(
        starting ? SystemSoundType.click : SystemSoundType.alert,
      );
    } catch (_) {
      // Keep speech input available if this platform does not support system tones.
    }
  }

  Widget _buildVoiceWaveform() {
    final level = _speechLevel;
    const heights = [7.0, 12.0, 17.0, 11.0, 6.0];
    return SizedBox(
      width: 22,
      height: 22,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(heights.length, (index) {
          final peak = heights[index];
          final height = 4 + (peak - 4) * (0.25 + level * 0.75);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 130),
              width: 2.5,
              height: height,
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          );
        }),
      ),
    );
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
    final pendingPhotoBytes = List<Uint8List>.from(_attachedImageBytes);
    final userMsgId = 'u_${DateTime.now().microsecondsSinceEpoch}';
    setState(() {
      _messages.add(
        _ChatMessage(
          id: userMsgId,
          text: text,
          isUser: true,
          createdAt: DateTime.now(),
          photoBytes: pendingPhotoBytes,
        ),
      );
      _attachedImagesBase64.clear();
      _attachedImageBytes.clear();
      _isSending = true;
    });
    _retainCurrentChat();
    _followLatestMessage = true;
    _scrollToLatest(force: true);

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

      final rawAnswer = response['answer']?.toString().trim() ?? '';
      final answerText = rawAnswer.isNotEmpty
          ? rawAnswer
          : switch (provider.currentLocale.languageCode) {
              'hi' => 'अभी जवाब तैयार नहीं हो सका। कृपया फिर से कोशिश करें।',
              'gu' =>
                'હમણાં જવાબ તૈયાર થઈ શક્યો નથી. કૃપા કરીને ફરી પ્રયાસ કરો.',
              _ => 'I couldn’t prepare a reply just now. Please try again.',
            };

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
            text: answerText,
            isUser: false,
            sources: sources,
            warnings: warnings,
            animateText: false,
            createdAt: DateTime.now(),
          ),
        );
        _isSending = false;
      });
      _retainCurrentChat();
      _scrollToLatest();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSending = false);
      _retainCurrentChat();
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
    _retainedConversationId = null;
    _retainedDraft = '';
    _retainedMessages = [];
    _retainedTests = [];
    _hasRetainedSession = false;
    setState(() {
      _conversationId = null;
      _messages.clear();
      _selectedTests.clear();
      _attachedImagesBase64.clear();
      _attachedImageBytes.clear();
      _showTestDetails = false;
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
      _retainCurrentChat();
      _followLatestMessage = true;
      _scrollToLatest(force: true);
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

  void _retainCurrentChat() {
    _hasRetainedSession = true;
    _retainedConversationId = _conversationId;
    _retainedDraft = _messageController.text;
    _retainedMessages = List<_ChatMessage>.unmodifiable(_messages);
    _retainedTests = List<_SelectedTestRef>.unmodifiable(_selectedTests);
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

  void _scrollToLatest({bool force = false}) {
    if (!force && !_followLatestMessage) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _scrollController.hasClients &&
          (force || _followLatestMessage)) {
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
      body: AnimatedPageContent(
        child: Column(
          children: [
            _buildTopHeader(context, l10n, provider, isConnected),
            if (!canChat)
              _ConnectionNotice(
                message: l10n.chatConnectionRequired,
                onSignIn: _openLogin,
                onRegister: _openRegistration,
              ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _showTestDetails
                    ? () => setState(() => _showTestDetails = false)
                    : null,
                child: _messages.isEmpty
                    ? _buildWelcome()
                    : NotificationListener<UserScrollNotification>(
                        onNotification: (notification) {
                          if (notification.direction != ScrollDirection.idle) {
                            _followLatestMessage =
                                notification.metrics.extentAfter < 96;
                          }
                          return false;
                        },
                        child: ListView.builder(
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
                              onSaveAsNote: message.isUser
                                  ? () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => NotesScreen(
                                          initialTranscript: message.text,
                                          initialPhotos: message.photoBytes,
                                        ),
                                      ),
                                    )
                                  : null,
                            );
                          },
                        ),
                      ),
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
      ),
    );
  }

  Widget _buildTopHeader(
    BuildContext context,
    AppLocalizations l10n,
    AppProvider provider,
    bool isConnected,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _showTestDetails
          ? () => setState(() => _showTestDetails = false)
          : null,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard(context),
          border: Border(
            bottom: BorderSide(color: AppTheme.borderColor(context)),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
            child: Row(
              children: [
                // Back to dashboard
                Tooltip(
                  message: l10n.navHome,
                  child: Material(
                    color: AppTheme.surfaceElevated(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: AppTheme.borderColor(context)),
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
                      child: SizedBox(
                        width: 42,
                        height: 42,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: AppTheme.textPrimary(context),
                          size: 21,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // AI avatar and live status dot
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.primaryGreen.withValues(alpha: 0.18),
                        ),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppTheme.primaryGreen,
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
                          border: Border.all(
                            color: AppTheme.surfaceCard(context),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 9),
                // The title follows the first question (or the live draft).
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 230),
                    switchInCurve: Curves.easeOutCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.18),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: _chatTitle().isEmpty
                        ? const SizedBox.shrink(key: ValueKey('empty_title'))
                        : Text(
                            _chatTitle(),
                            key: ValueKey(_chatTitle()),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppTheme.textPrimary(context),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 4),
                // Previous Chats button
                Tooltip(
                  message: 'Previous chats',
                  child: Material(
                    color: AppTheme.surfaceElevated(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: AppTheme.borderColor(context)),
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
                          color: AppTheme.textPrimary(context),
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
                    color: AppTheme.surfaceElevated(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: AppTheme.borderColor(context)),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _isSending ? null : _startNewConversation,
                      child: SizedBox(
                        width: 42,
                        height: 42,
                        child: Icon(
                          Icons.add_comment_rounded,
                          color: AppTheme.textPrimary(context),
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
                                  _showTestDetails = false;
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
                                  _retainCurrentChat();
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

    final isDark = AppTheme.isDark(context);
    final panelColor = isDark
        ? const Color(0xFF183044)
        : const Color(0xFFEAF3FF);
    final textColor = isDark
        ? const Color(0xFFE3F0FF)
        : const Color(0xFF183B5B);
    final borderColor = isDark
        ? const Color(0xFF2C4C66)
        : const Color(0xFFC9DDF2);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasDirectImages)
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _attachedImageBytes.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.memory(
                        _attachedImageBytes[index],
                        width: 34,
                        height: 34,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: -3,
                      right: -3,
                      child: InkWell(
                        onTap: () => setState(() {
                          _attachedImageBytes.removeAt(index);
                          _attachedImagesBase64.removeAt(index);
                        }),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.black87,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 11,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Material(
            color: AppTheme.surfaceCard(context),
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: hasLinked
                  ? () => setState(() => _showTestDetails = !_showTestDetails)
                  : null,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: AppTheme.borderColor(context)),
                ),
                child: Row(
                  children: [
                    Icon(
                      hasLinked
                          ? Icons.assignment_rounded
                          : Icons.photo_library_outlined,
                      size: 18,
                      color: AppTheme.primaryGreen,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hasLinked
                            ? '${_selectedTests.length} test${_selectedTests.length == 1 ? '' : 's'} attached${_showTestDetails ? ' · tap to hide' : ' · tap for details'}'
                            : '${_attachedImageBytes.length} crop photo${_attachedImageBytes.length == 1 ? '' : 's'} attached',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary(context),
                        ),
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {
                        setState(() => _showTestDetails = false);
                        _pickDiagnosisContext(provider);
                      },
                      child: Text(hasLinked ? 'Add / Change' : 'Add test'),
                    ),
                    if (hasLinked)
                      IconButton(
                        tooltip: 'Clear attached tests',
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints.tightFor(
                          width: 34,
                          height: 34,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: () => setState(() {
                          _selectedTests.clear();
                          _showTestDetails = false;
                          _retainCurrentChat();
                        }),
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppTheme.textSecondary(context),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !_showTestDetails || !hasLinked
                ? const SizedBox.shrink()
                : Container(
                    margin: const EdgeInsets.only(top: 7),
                    constraints: const BoxConstraints(maxHeight: 176),
                    decoration: BoxDecoration(
                      color: panelColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.16 : 0.07,
                          ),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 5, 6, 2),
                          child: Row(
                            children: [
                              Icon(
                                Icons.fact_check_outlined,
                                size: 17,
                                color: textColor,
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  'Attached test details',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: textColor,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Close details',
                                visualDensity: VisualDensity.compact,
                                constraints: const BoxConstraints.tightFor(
                                  width: 34,
                                  height: 34,
                                ),
                                padding: EdgeInsets.zero,
                                onPressed: () =>
                                    setState(() => _showTestDetails = false),
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: textColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Flexible(
                          child: ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                            itemCount: _selectedTests.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 5),
                            itemBuilder: (context, index) {
                              final test = _selectedTests[index];
                              final record = provider.history
                                  .cast<dynamic>()
                                  .firstWhere(
                                    (item) => item?.sampleId == test.sampleId,
                                    orElse: () => null,
                                  );
                              final timestamp = record == null
                                  ? null
                                  : DateTime.tryParse(
                                      record.timestamp.toString(),
                                    )?.toLocal();
                              final dateText = timestamp == null
                                  ? 'Date unavailable'
                                  : '${timestamp.day.toString().padLeft(2, '0')}/${timestamp.month.toString().padLeft(2, '0')}/${timestamp.year} · ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
                              final crop =
                                  record?.crop?.toString() ??
                                  'Crop not recorded';
                              final kind =
                                  record?.diagnosisType?.toString() ??
                                  test.diagnosisType;
                              final result =
                                  record?.leafDisease?.toString() ??
                                  record?.soilStatus?.toString() ??
                                  record?.overallRiskLevel?.toString() ??
                                  'Result unavailable';
                              final confidence =
                                  record?.leafConfidence ??
                                  record?.soilConfidence;
                              final accuracy = confidence == null
                                  ? 'Confidence unavailable'
                                  : 'Confidence ${confidence.toStringAsFixed(0)}%';
                              return Container(
                                padding: const EdgeInsets.fromLTRB(9, 7, 4, 7),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF203B51)
                                      : Colors.white.withValues(alpha: 0.78),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.eco_outlined,
                                      size: 17,
                                      color: textColor,
                                    ),
                                    const SizedBox(width: 7),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            test.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: textColor,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '$crop · $kind · $dateText',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              color: textColor.withValues(
                                                alpha: 0.82,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            '$result · $accuracy',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              color: textColor.withValues(
                                                alpha: 0.82,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Remove test',
                                      visualDensity: VisualDensity.compact,
                                      constraints:
                                          const BoxConstraints.tightFor(
                                            width: 32,
                                            height: 32,
                                          ),
                                      padding: EdgeInsets.zero,
                                      onPressed: () => setState(() {
                                        _selectedTests.removeWhere(
                                          (item) =>
                                              item.sampleId == test.sampleId,
                                        );
                                        if (_selectedTests.isEmpty) {
                                          _showTestDetails = false;
                                        }
                                        _retainCurrentChat();
                                      }),
                                      icon: Icon(
                                        Icons.close_rounded,
                                        size: 16,
                                        color: textColor,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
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

  Widget _buildWelcome() {
    final l10n = AppLocalizations.of(context)!;
    final isDark = AppTheme.isDark(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 26),
            decoration: BoxDecoration(
              color: AppTheme.surfaceCard(context),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.borderColor(context)),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.forestGreen.withValues(
                    alpha: isDark ? 0.12 : 0.06,
                  ),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.eco_rounded,
                    color: AppTheme.primaryGreen,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.chatWelcomeGreeting,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.textPrimary(context),
                    fontSize: 20,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.chatWelcomeBody,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.textSecondary(context),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildComposer(AppLocalizations l10n, bool canChat) {
    final canSend =
        canChat && !_isSending && _messageController.text.trim().isNotEmpty;
    final localeCode = context.read<AppProvider>().currentLocale.languageCode;
    final voiceHint = _isListening
        ? switch (localeCode) {
            'hi' => 'सुन रहा है… रुकें तो पूरा होगा',
            'gu' => 'સાંભળી રહ્યું છે… વિરામ આપો',
            _ => 'Listening… pause to finish',
          }
        : l10n.chatInputHint;
    final voiceTooltip = _isListening
        ? switch (localeCode) {
            'hi' => 'आवाज़ रोकें',
            'gu' => 'વોઇસ રોકો',
            _ => 'Stop voice input',
          }
        : switch (localeCode) {
            'hi' => 'बोलकर लिखें',
            'gu' => 'બોલીને લખો',
            _ => 'Speak your message',
          };
    final hasAttachments =
        _selectedTests.isNotEmpty || _attachedImagesBase64.isNotEmpty;
    final hasDraft = _messageController.text.trim().isNotEmpty;
    final isComposerActive =
        hasDraft || _messageFocusNode.hasFocus || _isListening;
    const composerBlue = Color(0xFF4C82F0);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 2, 10, 6),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppTheme.surfaceElevated(context),
            borderRadius: BorderRadius.circular(36),
            border: Border.all(
              color: isComposerActive
                  ? composerBlue.withValues(alpha: 0.72)
                  : AppTheme.borderColor(context),
              width: isComposerActive ? 1.4 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: composerBlue.withValues(
                  alpha: isComposerActive ? 0.24 : 0.13,
                ),
                blurRadius: isComposerActive ? 24 : 17,
                spreadRadius: isComposerActive ? 1.2 : 0,
                offset: const Offset(0, 5),
              ),
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: AppTheme.isDark(context) ? 0.18 : 0.055,
                ),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 38,
                height: 40,
                child: IconButton(
                  tooltip: 'Add a test record or crop photo',
                  onPressed: canChat && !_isSending
                      ? () {
                          setState(() => _showTestDetails = false);
                          _showAttachmentOptions(context.read<AppProvider>());
                        }
                      : null,
                  style: IconButton.styleFrom(
                    foregroundColor: AppTheme.primaryGreen,
                    shape: const CircleBorder(),
                  ),
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.add_rounded, size: 28),
                      if (hasAttachments)
                        Positioned(
                          right: -1,
                          top: -1,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryGreen,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.surfaceElevated(context),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: TextField(
                  controller: _messageController,
                  focusNode: _messageFocusNode,
                  enabled: canChat && !_isSending,
                  minLines: 1,
                  maxLines: 2,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.send,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(fontSize: 14.5, height: 1.3),
                  onTap: () {
                    if (_showTestDetails) {
                      setState(() => _showTestDetails = false);
                    }
                  },
                  onSubmitted: (_) => _sendMessage(),
                  decoration: InputDecoration(
                    hintText: voiceHint,
                    hintMaxLines: 1,
                    hintStyle: const TextStyle(
                      fontSize: 14,
                      overflow: TextOverflow.ellipsis,
                    ),
                    filled: false,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 6,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              SizedBox(
                width: 38,
                height: 40,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: BoxDecoration(
                    color: _isListening
                        ? AppTheme.primaryGreen.withValues(alpha: 0.12)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    boxShadow: _isListening
                        ? [
                            BoxShadow(
                              color: AppTheme.primaryGreen.withValues(
                                alpha: 0.18 + _speechLevel * 0.16,
                              ),
                              blurRadius: 7 + _speechLevel * 5,
                              spreadRadius: _speechLevel * 1.2,
                            ),
                          ]
                        : const [],
                  ),
                  child: IconButton(
                    tooltip: voiceTooltip,
                    onPressed: _isSending ? null : _toggleVoiceInput,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 38,
                      height: 40,
                    ),
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) => ScaleTransition(
                        scale: animation,
                        child: FadeTransition(opacity: animation, child: child),
                      ),
                      child: _isListening
                          ? KeyedSubtree(
                              key: const ValueKey('speech_waveform'),
                              child: _buildVoiceWaveform(),
                            )
                          : Icon(
                              Icons.mic_none_rounded,
                              key: const ValueKey('speech_microphone'),
                              color: AppTheme.primaryGreen,
                              size: 22,
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 42,
                height: 42,
                child: Tooltip(
                  message: 'Send message',
                  child: FilledButton(
                    onPressed: canSend ? _sendMessage : null,
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: const Color(0xFF3867E8),
                      disabledBackgroundColor: const Color(0xFF9EB9F5),
                      disabledForegroundColor: Colors.white70,
                      elevation: 2,
                      shadowColor: const Color(0x553867E8),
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
                        : const Icon(Icons.send_rounded, size: 22),
                  ),
                ),
              ),
            ],
          ),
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
  const _MessageBubble({
    super.key,
    required this.message,
    this.onTextProgress,
    this.onSaveAsNote,
  });

  final _ChatMessage message;
  final VoidCallback? onTextProgress;
  final VoidCallback? onSaveAsNote;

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
    final answerWordCount = message.text.trim().split(RegExp(r'\s+')).length;
    final isLongAnswer =
        !message.isUser && (message.text.length > 600 || answerWordCount > 45);
    final localeCode = (AppLocalizations.of(context)?.localeName ?? 'en')
        .split('_')
        .first;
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
                    ? Text(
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
                                ? _StreamingMarkdownText(
                                    text: _answerPreview(message.text),
                                    animate: false,
                                    textColor: textColor,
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
                                onPressed: () =>
                                    setState(() => _isExpanded = !_isExpanded),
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
              if (message.isUser && widget.onSaveAsNote != null)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: widget.onSaveAsNote,
                    icon: const Icon(Icons.bookmark_add_outlined, size: 17),
                    label: Text(AppLocalizations.of(context)!.notesSaveAs),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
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
              if (message.warnings.isNotEmpty)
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
                              ...message.warnings.map(
                                (warning) => _MessageMetaCard(
                                  icon: Icons.warning_amber_rounded,
                                  color: const Color(0xFF9A5A08),
                                  text: warning,
                                ),
                              ),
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

  String _answerPreview(String text) {
    final tokens = RegExp(r'\S+\s*').allMatches(text).toList();
    if (tokens.length <= 38) return text;
    return '${tokens.take(38).map((token) => token.group(0)).join().trimRight()} …';
  }
}

String _normalizeAssistantMarkdown(String text) {
  var formatted = text.trim();
  if (formatted.isEmpty) return formatted;

  formatted = formatted
      .replaceAll(
        RegExp(
          r'GUAVA CROP HEALTH\s*\?\s*DISEASE\s*&\s*NUTRIENT MANAGEMENT',
          caseSensitive: false,
        ),
        'Guava Crop Health',
      )
      .replaceAll(
        RegExp(r'Diagnostic caution:', caseSensitive: false),
        '\n\n**Diagnostic caution:**',
      )
      .replaceAll(
        RegExp(r'Typical leaf symptoms:', caseSensitive: false),
        '\n\n**Typical leaf symptoms:**',
      )
      .replaceAll(
        RegExp(
          r'(According to verified agricultural knowledge records:)',
          caseSensitive: false,
        ),
        '**Verified Answer**',
      );

  formatted = formatted.replaceAllMapped(
    RegExp(
      r'^\s*(?:\*\*)?(Result|What it means|In simple words|Meaning|Next step|Recommendation|Important|Caution|Warning|Diagnostic caution|Typical leaf symptoms)(?:\*\*)?\s*[:：]\s*(?:\*\*)?',
      caseSensitive: false,
      multiLine: true,
    ),
    (match) => '**${match.group(1)}:**',
  );

  final importantTerms = <String>[
    'Anthracnose (Anthracnose)',
    'Colletotrichum',
    'C. gloeosporioides',
    'Guava',
    'phosphorus deficiency',
    'root stress',
    'nutrient disorder',
  ]..sort((a, b) => b.length.compareTo(a.length));
  for (final term in importantTerms) {
    formatted = formatted.replaceAllMapped(
      RegExp(RegExp.escape(term), caseSensitive: false),
      (match) {
        final value = match.group(0)!;
        if (RegExp(r'\*\*[^*]*$')
            .hasMatch(formatted.substring(0, match.start))) {
          return value;
        }
        return '**$value**';
      },
    );
  }

  final lines = formatted.split('\n');
  final cleaned = <String>[];
  for (final rawLine in lines) {
    var line = rawLine.trim();
    if (line.isEmpty) {
      if (cleaned.isNotEmpty && cleaned.last.isNotEmpty) cleaned.add('');
      continue;
    }
    if (line.startsWith('-') ||
        line.startsWith('* ') ||
        line.startsWith('•') ||
        RegExp(r'^\d+[.)]\s+').hasMatch(line)) {
      line = line.replaceFirst(RegExp(r'^[-*•]\s*'), '- ');
    }
    cleaned.add(line);
  }
  return cleaned.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n');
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

  @override
  void didUpdateWidget(covariant _StreamingMarkdownText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text || widget.animate != oldWidget.animate) {
      _initStream();
    }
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
    final formattedText = _normalizeAssistantMarkdown(currentText);

    return MarkdownBody(
      data: formattedText,
      // Keep the conversation ListView as the only scrollable. Selectable
      // markdown creates nested editable scroll regions on Android, which can
      // leave the reply area looking blank and prevent the page from scrolling.
      selectable: false,
      styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
        p: TextStyle(color: widget.textColor, height: 1.45, fontSize: 14),
        strong: TextStyle(
          color: AppTheme.isDark(context)
              ? AppTheme.darkAccent
              : AppTheme.forestGreen,
          fontWeight: FontWeight.w800,
        ),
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
