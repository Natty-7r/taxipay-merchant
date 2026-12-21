import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand_shell.dart';
import '../../../core/widgets/common.dart';
import '../../auth/presentation/session_controller.dart';
import '../data/merchant_api.dart';
import '../data/merchant_models.dart';

/// Where Taxi Pay sends what passengers pay: a bank account or a mobile-money wallet.
/// Needed before the first operation.
class PayoutScreen extends ConsumerStatefulWidget {
  const PayoutScreen({super.key});

  @override
  ConsumerState<PayoutScreen> createState() => _PayoutScreenState();
}

class _PayoutScreenState extends ConsumerState<PayoutScreen> {
  /// Banks and wallets on EthSwitch; passengers pay the chosen account by bank QR.
  static const _banks = [
    'CBE', 'Awash Bank', 'Dashen Bank', 'Bank of Abyssinia', 'Siinqee Bank', 'Coopbank', 'Hibret Bank', 'Wegagen Bank',
    'Nib Bank', 'Zemen Bank', 'Oromia Bank', 'Bunna Bank', 'Berhan Bank', 'Abay Bank', 'Enat Bank', 'Amhara Bank',
    'Global Bank', 'Tsehay Bank', 'Ahadu Bank', 'Gadaa Bank', 'Hijra Bank', 'ZamZam Bank', 'Lion Bank',
  ];
  static const _wallets = ['M-Pesa', 'Telebirr', 'CBE Birr'];
  bool _other = false;

  final _form = GlobalKey<FormState>();
  final _provider = TextEditingController();
  final _accountName = TextEditingController();
  final _accountNumber = TextEditingController();
  String _method = 'MOBILE_MONEY';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final session = ref.read(sessionProvider).value;
    final payout = session?.merchant?.payout;
    if (payout != null) {
      _method = payout.method;
      _provider.text = payout.provider;
      _accountName.text = payout.accountName;
      _accountNumber.text = payout.accountNumber;
    } else {
      _provider.text = _wallets.first;
      _accountName.text = session?.me.fullName ?? '';
      _accountNumber.text = session?.me.phoneNumber ?? '';
    }
  }

  @override
  void dispose() {
    _provider.dispose();
    _accountName.dispose();
    _accountNumber.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await runAction(context, () async {
      await ref.read(merchantApiProvider).setPayout(Payout(
            method: _method,
            provider: _provider.text.trim(),
            accountName: _accountName.text.trim(),
            accountNumber: _accountNumber.text.trim(),
          ));
      await ref.read(sessionProvider.notifier).reload();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.payoutSaved)));
        context.pop();
      }
    });
    if (mounted && !ok) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final choices = _method == 'BANK_ACCOUNT' ? _banks : _wallets;
    final known = choices.contains(_provider.text);
    final showOther = _other || (!known && _provider.text.isNotEmpty);
    return AuthScaffold(
      onBack: Navigator.canPop(context) ? () => context.pop() : null,
      title: l10n.payoutHeadline,
      subtitle: l10n.payoutIntro,
      step: StepProgress(current: 3, labels: [l10n.stepAccount, l10n.stepBusiness, l10n.stepPayout]),
      children: [
        Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(
                child: _MethodCard(
                  icon: AppIcons.accountBalanceWalletOutlined,
                  label: l10n.mobileMoney,
                  selected: _method == 'MOBILE_MONEY',
                  onTap: () => _pickMethod('MOBILE_MONEY'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MethodCard(
                  icon: AppIcons.bank,
                  label: l10n.bankAccount,
                  selected: _method == 'BANK_ACCOUNT',
                  onTap: () => _pickMethod('BANK_ACCOUNT'),
                ),
              ),
            ]),
            const SizedBox(height: 22),
            Text(l10n.chooseInstitution, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _TileGrid(children: [
              for (final p in choices)
                _InstitutionTile(
                  name: p,
                  selected: !showOther && _provider.text == p,
                  onTap: () => setState(() {
                    _other = false;
                    _provider.text = p;
                  }),
                ),
              _InstitutionTile(
                name: l10n.otherInstitution,
                icon: AppIcons.add,
                selected: showOther,
                onTap: () => setState(() {
                  _other = true;
                  if (choices.contains(_provider.text)) _provider.text = '';
                }),
              ),
            ]),
            if (showOther) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _provider,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l10n.providerName, prefixIcon: const Icon(AppIcons.bank)),
                validator: (v) => requiredValidator(context, v),
              ),
            ],
            const SizedBox(height: 20),
            TextFormField(
              controller: _accountName,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.accountName, prefixIcon: const Icon(AppIcons.person)),
              validator: (v) => requiredValidator(context, v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _accountNumber,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: _method == 'MOBILE_MONEY' ? l10n.walletPhone : l10n.accountNumber,
                prefixIcon: Icon(_method == 'MOBILE_MONEY' ? AppIcons.phone : AppIcons.creditCard),
              ),
              validator: (v) => requiredValidator(context, v),
            ),
            const SizedBox(height: 16),
            InfoNote(icon: AppIcons.qrCode2, text: l10n.payoutQrNote, gold: true),
            const SizedBox(height: 24),
            FilledButton(onPressed: _busy ? null : _save, child: Text(l10n.save)),
          ]),
        ),
      ],
    );
  }

  void _pickMethod(String method) => setState(() {
        _method = method;
        _other = false;
        _provider.text = (method == 'BANK_ACCOUNT' ? _banks : _wallets).first;
      });
}

/// Three tiles a row. Plain rows (not a GridView) so the page can size itself around them.
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const perRow = 3;
    return Column(children: [
      for (var i = 0; i < children.length; i += perRow) ...[
        if (i > 0) const SizedBox(height: 10),
        Row(children: [
          for (var j = i; j < i + perRow; j++) ...[
            if (j > i) const SizedBox(width: 10),
            Expanded(child: j < children.length ? AspectRatio(aspectRatio: 1.05, child: children[j]) : const SizedBox()),
          ],
        ]),
      ],
    ]);
  }
}

/// Bank account or mobile money, as a big selectable card.
class _MethodCard extends StatelessWidget {
  const _MethodCard({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: selected ? (dark ? AppTheme.accent : AppTheme.ink) : scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppTheme.radius + 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radius + 2),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: selected ? (dark ? AppTheme.ink : AppTheme.accent) : scheme.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 19, color: selected ? (dark ? AppTheme.accent : AppTheme.ink) : scheme.onSurface),
              ),
              const Spacer(),
              Icon(selected ? AppIcons.circleCheck : AppIcons.circle,
                  size: 20, color: selected ? (dark ? AppTheme.ink : AppTheme.accent) : scheme.outline),
            ]),
            const SizedBox(height: 14),
            Text(label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: selected ? (dark ? AppTheme.ink : Colors.white) : scheme.onSurface,
                )),
          ]),
        ),
      ),
    );
  }
}

/// A bank or wallet with a coloured monogram; gold ring when chosen.
class _InstitutionTile extends StatelessWidget {
  const _InstitutionTile({required this.name, required this.selected, required this.onTap, this.icon});

  final String name;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  static const _tints = [AppTheme.royal, Color(0xFF0B7A5A), Color(0xFFB45309), Color(0xFF475569), AppTheme.ink];

  /// Main colours of the best-known ones; the rest get a calm tint from their name.
  static const _brand = {
    'M-Pesa': Color(0xFF00A650),
    'Telebirr': Color(0xFF0E76BC),
    'CBE Birr': Color(0xFF7B2B83),
    'CBE': Color(0xFF7B2B83),
    'Dashen Bank': Color(0xFF0B3C8C),
    'Siinqee Bank': Color(0xFF8A1538),
    'Awash Bank': Color(0xFFE87722),
    'Bank of Abyssinia': Color(0xFFD4A017),
    'Coopbank': Color(0xFF00809D),
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = _brand[name] ?? _tints[name.codeUnits.fold<int>(0, (a, b) => a + b) % _tints.length];
    final words =
        name.split(RegExp(r'[\s-]+')).where((w) => w.isNotEmpty && !const {'bank', 'of'}.contains(w.toLowerCase())).toList();
    final mono = words.isEmpty
        ? name.substring(0, 1)
        : words.length == 1
            ? words.first.substring(0, words.first.length < 3 ? words.first.length : 3).toUpperCase()
            : words.take(2).map((w) => w[0]).join().toUpperCase();
    return Material(
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        side: BorderSide(color: selected ? AppTheme.accent : Colors.transparent, width: 2),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radius)),
        onTap: onTap,
        child: Stack(children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: icon == null ? tint : scheme.surface, borderRadius: BorderRadius.circular(12)),
                child: icon != null
                    ? Icon(icon, size: 20, color: scheme.onSurface)
                    : Text(mono, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
              ),
              const SizedBox(height: 8),
              Text(name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, height: 1.15, fontWeight: selected ? FontWeight.w800 : FontWeight.w600)),
            ]),
          ),
          if (selected)
            const Positioned(
              top: 6,
              right: 6,
              child: CircleAvatar(radius: 9, backgroundColor: AppTheme.accent, child: Icon(AppIcons.check, size: 12, color: AppTheme.ink)),
            ),
        ]),
      ),
    );
  }
}
