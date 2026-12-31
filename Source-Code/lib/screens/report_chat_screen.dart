import 'package:material_ui/material_ui.dart';

import '../models/notification_models.dart';
import '../models/pet_report.dart';
import '../services/database_repository.dart';
import '../widgets/app_card.dart';

class ReportChatScreen extends StatefulWidget {
  const ReportChatScreen({
    super.key,
    required this.report,
    this.currentUserId = 'current-user',
    DatabaseRepository? repository,
  }) : _repository = repository;

  final PetReport report;
  final String currentUserId;
  final DatabaseRepository? _repository;

  @override
  State<ReportChatScreen> createState() => _ReportChatScreenState();
}

class _ReportChatScreenState extends State<ReportChatScreen> {
  final _messageController = TextEditingController();
  late final DatabaseRepository _repository = widget._repository ?? BackendDatabaseRepository();

  final List<ChatMessage> _messages = [];
  bool _loading = false;
  bool _sending = false;
  String? _error;

  String get _threadId => 'thread-${widget.report.id}';

  @override
  void initState() {
    super.initState();
    if (_repository.isConfigured) {
      _loadMessages();
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final loaded = await _repository.getMessages(_threadId);
      if (!mounted) return;
      setState(() {
        _messages
          ..clear()
          ..addAll(loaded);
      });
    } on DatabaseException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _sending) return;

    final message = ChatMessage(
      id: 'msg-${DateTime.now().microsecondsSinceEpoch}',
      threadId: _threadId,
      senderId: widget.currentUserId,
      recipientId: 'reporter-${widget.report.id}',
      body: text,
      sentAt: DateTime.now(),
    );

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      if (_repository.isConfigured) {
        await _repository.sendMessage(message);
      }
      if (!mounted) return;
      setState(() {
        _messages.add(message);
        _messageController.clear();
      });
    } on DatabaseException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Discuss · ${widget.report.name}'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: AppCard(
                color: colors.primaryContainer.withValues(alpha: 0.4),
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 18, color: colors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Your phone number and email stay hidden. Meet only in safe public places.',
                        style: textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: AppCard(
                  color: colors.errorContainer.withValues(alpha: 0.7),
                  padding: const EdgeInsets.all(10),
                  child: Text(_error!, style: TextStyle(color: colors.onErrorContainer, fontSize: 12.5)),
                ),
              ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _messages.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'Start a conversation about ${widget.report.name} (${widget.report.area}).',
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _messages.length,
                          itemBuilder: (context, index) {
                            final msg = _messages[index];
                            final isMe = msg.senderId == widget.currentUserId;
                            return Align(
                              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                constraints: const BoxConstraints(maxWidth: 280),
                                decoration: BoxDecoration(
                                  color: isMe ? colors.primary : colors.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      msg.body,
                                      style: TextStyle(color: isMe ? Colors.white : colors.onSurface),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${isMe ? 'You' : 'Reporter'} · ${_formatTime(msg.sentAt)}',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: isMe ? Colors.white70 : colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Write a message...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
