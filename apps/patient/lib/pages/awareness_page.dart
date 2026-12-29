import 'package:flutter/material.dart';
import '../colors/colors.dart';
import '../l10n/app_localizations.dart';
import '../model/awareness.dart';
import '../utils/app_toast.dart';
import '../utils/friendly_date.dart';

/// Landing page after login: foot-care awareness plus diabetic-foot
/// forums, conferences and courses.
class AwarenessPage extends StatefulWidget {
  const AwarenessPage({super.key});

  @override
  State<AwarenessPage> createState() => _AwarenessPageState();
}

class _AwarenessPageState extends State<AwarenessPage> {
  EventKind? _filter; // null = all
  final Set<String> _interested = {};

  IconData _icon(EventKind k) => switch (k) {
        EventKind.forum => Icons.forum_outlined,
        EventKind.conference => Icons.groups_outlined,
        EventKind.course => Icons.school_outlined,
      };

  String _kindLabel(S s, EventKind k) => switch (k) {
        EventKind.forum => s.forums,
        EventKind.conference => s.conferences,
        EventKind.course => s.courses,
      };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final events = AwarenessData.events
        .where((e) => _filter == null || e.kind == _filter)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Text(
          s.awarenessTitle,
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          s.awarenessSubtitle,
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.health_and_safety,
                        color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(
                      s.footCareTips,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (final tip in AwarenessData.tips)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(Icons.check_circle,
                              size: 16, color: AppColors.primary),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(tip.text)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          s.eventsTitle,
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              label: Text(s.all),
              selected: _filter == null,
              onSelected: (_) => setState(() => _filter = null),
            ),
            for (final k in EventKind.values)
              ChoiceChip(
                avatar: Icon(_icon(k), size: 18),
                label: Text(_kindLabel(s, k)),
                selected: _filter == k,
                onSelected: (_) => setState(() => _filter = k),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (final e in events) _eventCard(context, s, e),
        const SizedBox(height: 8),
        Text(
          s.eventsNote,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
        ),
      ],
    );
  }

  Widget _eventCard(BuildContext context, S s, AwarenessEvent e) {
    final theme = Theme.of(context);
    final interested = _interested.contains(e.id);
    return Card(
      margin: const EdgeInsets.only(top: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openDetails(context, s, e),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_icon(e.kind), color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _kindLabel(s, e.kind),
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      e.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${shortDate(e.date)} · ${clock(e.date)} · '
                      '${e.online ? s.online : s.inPerson}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (interested)
                const Icon(Icons.bookmark, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }

  void _openDetails(BuildContext context, S s, AwarenessEvent e) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        // Rebuilds when the bookmark toggles.
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            final interested = _interested.contains(e.id);
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Chip(
                      avatar: Icon(_icon(e.kind), size: 18),
                      label: Text(_kindLabel(s, e.kind)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      e.title,
                      style: Theme.of(ctx)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.event, size: 18),
                        const SizedBox(width: 8),
                        Text('${shortDate(e.date)} · ${clock(e.date)}'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          e.online ? Icons.videocam_outlined : Icons.place_outlined,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(e.online ? s.online : s.inPerson),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(e.description),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        icon: Icon(interested
                            ? Icons.bookmark_remove_outlined
                            : Icons.bookmark_add_outlined),
                        label: Text(
                            interested ? s.removeInterest : s.imInterested),
                        onPressed: () {
                          setState(() {
                            if (interested) {
                              _interested.remove(e.id);
                            } else {
                              _interested.add(e.id);
                            }
                          });
                          setSheet(() {});
                          if (!interested) {
                            AppToast.success(
                                context: context, message: s.interestSaved);
                          }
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
}
