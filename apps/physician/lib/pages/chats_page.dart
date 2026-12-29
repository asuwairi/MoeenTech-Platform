import 'dart:async';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../model/chat.dart';
import '../model/user.dart';
import '../services/chat_api.dart';
import '../utils/app_toast.dart';

String _hm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Doctor inbox: patients can only request a chat — the doctor accepts or declines here.
class ChatsPage extends StatefulWidget {
  final User doctor;
  const ChatsPage({super.key, required this.doctor});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  Timer? _poll;
  List<ChatThread> _threads = const [];
  bool _loading = true;
  bool _offline = false;
  final Set<String> _busy = {};

  @override
  void initState() {
    super.initState();
    _load();
    _poll = Timer.periodic(const Duration(seconds: 4), (_) => _load());
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final t = await ChatApi.instance.threadsFor(widget.doctor.name);
      if (!mounted) return;
      setState(() {
        _threads = t;
        _loading = false;
        _offline = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _offline = true;
      });
    }
  }

  Future<void> _decide(ChatThread t, String action) async {
    final s = S.of(context);
    setState(() => _busy.add(t.id));
    try {
      await ChatApi.instance.decide(t.id, action);
      await _load();
      if (!mounted) return;
      AppToast.success(
        context: context,
        message: action == 'accept' ? s.chatAcceptedToast : s.chatDeclinedToast,
      );
    } catch (_) {
      if (mounted) AppToast.error(context: context, message: s.chatOffline);
    } finally {
      if (mounted) setState(() => _busy.remove(t.id));
    }
  }

  void _open(ChatThread t) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => DoctorChatScreen(thread: t)))
        .then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    if (_loading) return const Center(child: CircularProgressIndicator());

    final pending =
        _threads.where((t) => t.status == ChatStatus.pending).toList();
    final open =
        _threads.where((t) => t.status == ChatStatus.accepted).toList();
    final past = _threads
        .where((t) =>
            t.status == ChatStatus.declined || t.status == ChatStatus.closed)
        .toList();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Text(
            s.chats,
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          if (_offline)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                s.chatOffline,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: 12),
          _section(context, s.chatRequests, pending.length),
          if (pending.isEmpty) Text(s.noChatRequests),
          for (final t in pending) _requestCard(context, s, t),
          const SizedBox(height: 16),
          _section(context, s.openChats, open.length),
          if (open.isEmpty) Text(s.noOpenChats),
          for (final t in open) _threadTile(context, s, t),
          if (past.isNotEmpty) ...[
            const SizedBox(height: 16),
            _section(context, s.pastChats, past.length),
            for (final t in past) _threadTile(context, s, t),
          ],
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, int count) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          '$title ($count)',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      );

  Widget _requestCard(BuildContext context, S s, ChatThread t) {
    final busy = _busy.contains(t.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.patientName,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            Text('${t.patientId} · ${_hm(t.updatedAt)}',
                style: Theme.of(context).textTheme.bodySmall),
            if (t.reason != null) ...[
              const SizedBox(height: 8),
              Text(t.reason!),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: busy ? null : () => _decide(t, 'accept'),
                    child: Text(s.accept),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: busy ? null : () => _decide(t, 'decline'),
                    child: Text(s.decline),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _threadTile(BuildContext context, S s, ChatThread t) {
    final last = t.messages.isEmpty ? null : t.messages.last;
    final label = switch (t.status) {
      ChatStatus.declined => s.chatDeclinedLabel,
      ChatStatus.closed => s.chatClosedLabel,
      _ => last?.text ?? s.chatNoMessages,
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person)),
        title: Text(t.patientName,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Text(_hm(t.updatedAt)),
        onTap: t.status == ChatStatus.declined ? null : () => _open(t),
      ),
    );
  }
}

class DoctorChatScreen extends StatefulWidget {
  final ChatThread thread;
  const DoctorChatScreen({super.key, required this.thread});

  @override
  State<DoctorChatScreen> createState() => _DoctorChatScreenState();
}

class _DoctorChatScreenState extends State<DoctorChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  Timer? _poll;
  late ChatThread _t = widget.thread;
  bool _busy = false;
  int _shown = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
    _poll = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_t.status == ChatStatus.accepted) _refresh();
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _apply(ChatThread t) {
    if (!mounted) return;
    setState(() => _t = t);
    if (t.messages.length != _shown) {
      _shown = t.messages.length;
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
      _apply(await ChatApi.instance.getThread(_t.id));
    } catch (_) {/* keep last known state */}
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _busy) return;
    final s = S.of(context);
    setState(() => _busy = true);
    try {
      _apply(await ChatApi.instance.send(_t.id, text));
      _input.clear();
    } catch (_) {
      if (mounted) AppToast.error(context: context, message: s.chatSendFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _close() async {
    final s = S.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.closeChat),
        content: Text(s.closeChatConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(s.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(s.closeChat)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      _apply(await ChatApi.instance.decide(_t.id, 'close'));
    } catch (_) {
      if (mounted) AppToast.error(context: context, message: s.chatOffline);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.locale,
      builder: (context, _, _) {
        final s = S.of(context);
        final theme = Theme.of(context);
        final live = _t.status == ChatStatus.accepted;
        return Scaffold(
          appBar: AppBar(
            title: Text(_t.patientName),
            actions: [
              if (live)
                IconButton(
                  tooltip: s.closeChat,
                  icon: const Icon(Icons.check_circle_outline),
                  onPressed: _close,
                ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.all(12),
                    children: [
                      for (final m in _t.messages)
                        Align(
                          alignment: m.fromDoctor
                              ? AlignmentDirectional.centerEnd
                              : AlignmentDirectional.centerStart,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.sizeOf(context).width * 0.75,
                            ),
                            decoration: BoxDecoration(
                              color: m.fromDoctor
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.text,
                                  style: TextStyle(
                                    color: m.fromDoctor
                                        ? theme.colorScheme.onPrimary
                                        : null,
                                  ),
                                ),
                                Text(
                                  _hm(m.createdAt),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: m.fromDoctor
                                        ? theme.colorScheme.onPrimary
                                            .withValues(alpha: 0.7)
                                        : theme.hintColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (live)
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
                                  horizontal: 16, vertical: 10),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: _busy ? null : _send,
                          icon: const Icon(Icons.send),
                        ),
                      ],
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(s.chatClosedLabel),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
