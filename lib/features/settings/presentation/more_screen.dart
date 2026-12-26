import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/locale.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_mode.dart';
import '../../../core/widgets/ui.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../auth/data/auth_api.dart';
import '../../auth/presentation/session_controller.dart';
import '../../inbox/data/inbox_api.dart';
import '../../inbox/data/inbox_models.dart';
import '../../../core/theme/app_icons.dart';

final telegramStatusProvider =
    FutureProvider.autoDispose<TelegramStatus>((ref) => ref.watch(inboxApiProvider).telegram());

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  Future<void> _connectTelegram(BuildContext context, WidgetRef ref) async {
    await runAction(context, () async {
      final link = await ref.read(inboxApiProvider).telegramLink();
      final opened = await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
      if (!opened) throw Exception('Could not open Telegram');
    });
  }

  Future<void> _setLanguage(BuildContext context, WidgetRef ref, String code) async {
    final me = ref.read(sessionProvider).value?.me;
    if (me == null) return;
    ref.read(localeProvider.notifier).set(Locale(code));
    await runAction(context, () => ref.read(authApiProvider).updateMe(fullName: me.fullName, email: me.email, language: code));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    final telegram = ref.watch(telegramStatusProvider);
    final locale = ref.watch(localeProvider)?.languageCode ?? Localizations.localeOf(context).languageCode;
    if (session == null) return const SizedBox.shrink();
    final me = session.me;
    final m = session.merchant;

    final themeMode = ref.watch(themeModeProvider);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    const onNavy = TextStyle(color: AppTheme.darkMuted, fontSize: 13);
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ListView(padding: const EdgeInsets.only(bottom: 32), children: [
        NavyHero(padding: const EdgeInsets.fromLTRB(20, 14, 20, 26), children: [
          Text(l10n.tabMore, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
          const SizedBox(height: 18),
          Row(children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.accent),
              child: InitialsAvatar(me.fullName, size: 58),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(me.fullName,
                    maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                Text(me.phoneNumber, style: onNavy),
                const SizedBox(height: 4),
                if (m == null)
                  Text('${l10n.driverRole} · ${session.businessName}', style: const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w700))
                else ...[
                  Text('${m.businessName} · ${humanize(m.businessType)}', style: const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w700)),
                  if (m.tin != null) Text('TIN ${m.tin}', style: onNavy),
                ],
              ]),
            ),
          ]),
        ]),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (m != null) ...[
              SectionLabel(l10n.businessSection),
              ListCard(children: [
                ListTile(
                  leading: const Icon(AppIcons.storefront),
                  title: Text(l10n.businessDetails),
                  subtitle: Text(humanize(m.status.name.toUpperCase())),
                  trailing: const Icon(AppIcons.chevronRight),
                  onTap: () => context.push('/setup/business'),
                ),
                ListTile(
                  leading: const Icon(AppIcons.accountBalanceWalletOutlined),
                  title: Text(l10n.settlementSection),
                  subtitle: Text(m.payout == null ? l10n.notSet : '${m.payout!.provider} · ${m.payout!.accountNumber}'),
                  trailing: const Icon(AppIcons.chevronRight),
                  onTap: () => context.push('/setup/payout'),
                ),
              ]),
            ],
            SectionLabel(l10n.account),
            ListCard(children: [
              ListTile(
                leading: const Icon(AppIcons.notificationsNoneRounded),
                title: Text(l10n.notifications),
                trailing: const Icon(AppIcons.chevronRight),
                onTap: () => context.push('/more/notifications'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Row(children: [
                  const Icon(AppIcons.telegram),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l10n.telegram, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(
                        switch (telegram) {
                          AsyncData(:final value) when value.linked =>
                            '${l10n.telegramConnected}${value.telegramUsername == null ? '' : ' (@${value.telegramUsername})'}',
                          _ => l10n.telegramNotConnected,
                        },
                        style: TextStyle(color: muted, fontSize: 12.5),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  switch (telegram) {
                    AsyncData(:final value) when value.linked => TextButton(
                        onPressed: () async {
                          if (await runAction(context, ref.read(inboxApiProvider).telegramUnlink)) {
                            ref.invalidate(telegramStatusProvider);
                          }
                        },
                        child: Text(l10n.disconnect)),
                    AsyncData(:final value) when value.botAvailable => FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        onPressed: () => _connectTelegram(context, ref),
                        child: Text(l10n.connect)),
                    _ => const SizedBox.shrink(),
                  },
                ]),
              ),
            ]),
            SectionLabel(l10n.preferences),
            ListCard(children: [
              ListTile(
                leading: const Icon(AppIcons.language),
                title: Text(l10n.language),
                trailing: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: const [ButtonSegment(value: 'en', label: Text('EN')), ButtonSegment(value: 'am', label: Text('አማ'))],
                  selected: {locale},
                  onSelectionChanged: (s) => _setLanguage(context, ref, s.first),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(AppIcons.contrast),
                    const SizedBox(width: 16),
                    Text(l10n.appearance, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  ]),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(value: ThemeMode.light, icon: const Icon(AppIcons.lightModeOutlined), label: Text(l10n.themeLight)),
                        ButtonSegment(value: ThemeMode.dark, icon: const Icon(AppIcons.darkModeOutlined), label: Text(l10n.themeDark)),
                        ButtonSegment(value: ThemeMode.system, icon: const Icon(AppIcons.brightnessAutoOutlined), label: Text(l10n.themeSystem)),
                      ],
                      selected: {themeMode},
                      onSelectionChanged: (s) => ref.read(themeModeProvider.notifier).set(s.first),
                    ),
                  ),
                ]),
              ),
              SwitchListTile(
                secondary: const Icon(AppIcons.localOfferOutlined),
                title: Text(l10n.offers),
                value: me.marketingOptIn,
                onChanged: (v) async {
                  final ok = await runAction(context,
                      () => ref.read(authApiProvider).updateMe(fullName: me.fullName, email: me.email, marketingOptIn: v));
                  if (ok) await ref.read(sessionProvider.notifier).reload();
                },
              ),
            ]),
            const SizedBox(height: 24),
            ListCard(children: [
              ListTile(
                leading: const Icon(AppIcons.logout, color: AppTheme.error),
                title: Text(l10n.logout, style: const TextStyle(color: AppTheme.error, fontWeight: FontWeight.w700)),
                onTap: () => ref.read(sessionProvider.notifier).logout(),
              ),
            ]),
          ]),
        ),
      ]),
      ),
    );
  }
}
