import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/brand_shell.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/session_controller.dart';
import '../data/merchant_api.dart';
import '../data/merchant_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_icons.dart';

/// Gate for businesses that aren't approved: status, reason, documents and resubmission.
class ApprovalStatusScreen extends ConsumerWidget {
  const ApprovalStatusScreen({super.key});

  Future<void> _upload(BuildContext context, WidgetRef ref) async {
    final type = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          for (final t in documentTypes)
            ListTile(leading: const Icon(AppIcons.description), title: Text(humanize(t)), onTap: () => Navigator.pop(context, t)),
        ]),
      ),
    );
    if (type == null) return;
    final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png']);
    if (file == null || !context.mounted) return;
    final ok = await runAction(context,
        () async => ref.read(merchantApiProvider).uploadDocument(type, await file.readAsBytes(), file.name));
    if (ok) await ref.read(sessionProvider.notifier).reload();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    if (session == null) return const SizedBox.shrink();
    final m = session.merchant;
    final status = session.context.status;
    final (title, info, icon, color) = switch (status) {
      MerchantStatus.rejected => (l10n.statusRejected, l10n.statusRejectedInfo, AppIcons.cancel, AppTheme.error),
      MerchantStatus.suspended => (l10n.statusSuspended, l10n.statusSuspendedInfo, AppIcons.block, AppTheme.error),
      _ => (l10n.statusPending, l10n.statusPendingInfo, AppIcons.hourglassTop, AppTheme.warning),
    };
    final canEdit = m != null && (status == MerchantStatus.pending || status == MerchantStatus.rejected);
    final documents = m?.documents ?? const <MerchantDocument>[];

    final rejected = status == MerchantStatus.rejected || status == MerchantStatus.suspended;
    return AuthScaffold(
      eyebrow: session.businessName,
      title: title,
      subtitle: info,
      actions: [
        IconButton(
          icon: const Icon(AppIcons.logout, color: Colors.white),
          tooltip: l10n.logout,
          onPressed: () => ref.read(sessionProvider.notifier).logout(),
        ),
      ],
      children: [
        _Timeline(steps: [
          (l10n.timelineAccount, _Step.done),
          (l10n.timelineBusiness, m != null ? _Step.done : _Step.next),
          (l10n.timelineReview, rejected ? _Step.failed : _Step.current),
          (l10n.timelineReady, _Step.next),
        ], color: color),
        if (session.context.statusReason != null) ...[
          const SizedBox(height: 14),
          InfoNote(icon: icon, text: '${l10n.reason}: ${session.context.statusReason}'),
        ],
        if (canEdit) ...[
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () => _upload(context, ref),
            icon: const Icon(AppIcons.uploadFile, size: 18),
            label: Text(l10n.uploadDocument),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => context.push('/setup/business'),
            icon: const Icon(AppIcons.storefront, size: 18),
            label: Text(l10n.businessDetails),
          ),
        ],
        if (m != null) ...[
          SectionLabel(l10n.documents),
          if (documents.isEmpty)
            Text(l10n.empty, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))
          else
            ListCard(children: [
              for (final d in documents)
                ListTile(
                  leading: const IconTile(AppIcons.insertDriveFile),
                  title: Text(humanize(d.type), style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${d.fileName} · ${dateTime(d.createdAt)}', maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
            ]),
        ],
        if (canEdit && status == MerchantStatus.rejected) ...[
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              final ok = await runAction(context, () => ref.read(merchantApiProvider).resubmit());
              if (ok) await ref.read(sessionProvider.notifier).reload();
            },
            child: Text(l10n.resubmit),
          ),
        ],
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => ref.read(sessionProvider.notifier).reload(),
          icon: const Icon(AppIcons.rotateCw, size: 16),
          label: Text(l10n.refresh),
        ),
      ],
    );
  }
}

enum _Step { done, current, failed, next }

/// Onboarding steps as a vertical timeline: done in green, the current one highlighted.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.steps, required this.color});

  final List<(String, _Step)> steps;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SoftCard(
      child: Column(children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Column(children: [
                _dot(steps[i].$2, scheme),
                if (i < steps.length - 1)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: steps[i].$2 == _Step.done ? AppTheme.success : scheme.outline,
                    ),
                  ),
              ]),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 3, bottom: i < steps.length - 1 ? 22 : 0),
                  child: Text(
                    steps[i].$1,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: steps[i].$2 == _Step.current || steps[i].$2 == _Step.failed ? FontWeight.w800 : FontWeight.w600,
                      color: steps[i].$2 == _Step.next ? scheme.onSurfaceVariant : scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ]),
          ),
      ]),
    );
  }

  Widget _dot(_Step step, ColorScheme scheme) => switch (step) {
        _Step.done => const CircleAvatar(radius: 12, backgroundColor: AppTheme.success, child: Icon(AppIcons.check, size: 14, color: Colors.white)),
        _Step.current => Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.18)),
            alignment: Alignment.center,
            child: Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
          ),
        _Step.failed => CircleAvatar(radius: 12, backgroundColor: color, child: const Icon(AppIcons.close, size: 14, color: Colors.white)),
        _Step.next => Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: scheme.outline, width: 2)),
          ),
      };
}
