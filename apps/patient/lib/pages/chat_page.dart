import 'dart:async';
import 'package:flutter/material.dart';
import '../colors/colors.dart';
import '../l10n/app_localizations.dart';
import '../model/chat.dart';
import '../model/patient.dart';
import '../services/api_service.dart';
import '../utils/app_toast.dart';
import '../utils/friendly_date.dart';

/// Patient side of the doctor chat. The patient can only *request* a chat;
/// messaging unlocks once the doctor accepts.
class ChatPage extends StatefulWidget {
  final Patient patient;
  const ChatPage({super.key, required this.patient});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _reason = TextEditingController();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  Timer? _poll;

  ChatThread? _thread;
  bool _loading = true;
  bool _offline = false;
  bool _busy = false;
  int _shownMessages = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
    _poll = Timer.periodic(const Duration(seconds: 3), (_) {
      final st = _thread?.status;
      if (st == ChatStatus.pending || st == ChatStatus.accepted) _refresh();
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _reason.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _apply(ChatThread? t) {
    if (!mounted) return;
    setState(() {
      _thread = t;
      _loading = false;
      _offline = false;
    });
    final count = t?.messages.length ?? 0;
    if (count != _shownMessages) {
      _shownMessages = count;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(
            _scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  Future<void> _refresh() async {
    try {
      final t = _thread == null
          ? await ApiService.instance.latestThread(widget.patient.id)
          : await ApiService.instance.getThread(_thread!.id);
      _apply(t);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _offline = true;
      });
    }
  }

  Future<void> _request() async {
    final s = S.of(context);
    setState(() => _busy = true);
    try {
      final t = await ApiService.instance.requestChat(
        patientId: widget.patient.id,
        patientName: widget.patient.name,
        physician: widget.patient.physician,
        reason: _reason.text,
      );
      _reason.clear();
      _apply(t);
      if (mounted) {
        AppToast.success(context: context, message: s.chatRequestSent);
      }
    } catch (_) {
      if (mounted) AppToast.error(context: context, message: s.chatOffline);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    final t = _thread;
    if (text.isEmpty || t == null || _busy) return;
    final s = S.of(context);
    setState(() => _busy = true);
    try {
      final updated = await ApiService.instance.sendMessage(t.id, text);
      _input.clear();
      _apply(updated);
    } catch (_) {
      if (mounted) AppToast.error(context: context, message: s.chatSendFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.locale,
      builder: (context, _, _) {
        final s = S.of(context);
        return Scaffold(
          appBar: AppBar(
            title: Text(s.chatWithDoctor),
          ),
          body: SafeArea(child: _body(context, s)),
        );
      },
    );
  }

  Widget _body(BuildContext context, S s) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_offline && _thread == null) {
      return _centered(
        context,
        icon: Icons.cloud_off,
        title: s.chatOffline,
        action: FilledButton(onPressed: _refresh, child: Text(s.retry)),
      );
    }
    final t = _thread;
    switch (t?.status) {
      case ChatStatus.pending:
        return _centered(
          context,
          icon: Icons.hourglass_top,
          title: s.chatPendingTitle,
          body: s.chatPendingBody(widget.patient.physician),
        );
      case ChatStatus.accepted:
        return _conversation(context, s, t!, canWrite: true);
      case ChatStatus.declined:
      case ChatStatus.closed:
      case null:
        return _requestView(context, s, t);
    }
  }

  Widget _requestView(BuildContext context, S s, ChatThread? previous) {
    final theme = Theme.of(context);
    final notice = switch (previous?.status) {
      ChatStatus.declined => s.chatDeclined(widget.patient.physician),
      ChatStatus.closed => s.chatClosed,
      _ => null,
    };
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (notice != null)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline),
                const SizedBox(width: 10),
                Expanded(child: Text(notice)),
              ],
            ),
          ),
        Icon(Icons.forum_outlined, size: 56, color: AppColors.primary),
        const SizedBox(height: 12),
        Text(
          s.chatWithDoctor,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          s.chatIntro(widget.patient.physician),
          textAlign: TextAlign.center,
          style: TextStyle(color: theme.hintColor),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _reason,
          maxLines: 3,
          maxLength: 500,
          decoration: InputDecoration(
            labelText: s.chatReasonHint,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _busy ? null : _request,
          icon: const Icon(Icons.send),
          label: Text(s.requestChat),
        ),
        const SizedBox(height: 12),
        Text(
          s.chatEmergencyNote,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
        ),
        if (previous != null && previous.messages.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Divider(),
          ...previous.messages.map((m) => _bubble(context, m)),
        ],
      ],
    );
  }

  Widget _conversation(
    BuildContext context,
    S s,
    ChatThread t, {
    required bool canWrite,
  }) {
    return Column(
      children: [
        Material(
          color: AppColors.secondary.withValues(alpha: 0.5),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.verified_user, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.chatAcceptedBy(t.physician),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: t.messages.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      s.chatNoMessages,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).hintColor),
                    ),
                  ),
                )
              : ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.all(12),
                  children: t.messages.map((m) => _bubble(context, m)).toList(),
                ),
        ),
        if (_offline)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              s.chatOffline,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 2000,
                  buildCounter: (_,
                          {required currentLength,
                          required isFocused,
                          maxLength}) =>
                      null,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: s.chatTypeMessage,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: s.chatSend,
                onPressed: _busy ? null : _send,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bubble(BuildContext context, ChatMessage m) {
    final theme = Theme.of(context);
    final mine = m.fromPatient;
    return Align(
      alignment:
          mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        decoration: BoxDecoration(
          color: mine
              ? AppColors.primary
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              m.text,
              style: TextStyle(color: mine ? Colors.white : null),
            ),
            const SizedBox(height: 2),
            Text(
              clock(m.createdAt),
              style: TextStyle(
                fontSize: 10,
                color: mine ? Colors.white70 : theme.hintColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _centered(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? body,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.primary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (body != null) ...[
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).hintColor),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action],
          ],
        ),
      ),
    );
  }
}
