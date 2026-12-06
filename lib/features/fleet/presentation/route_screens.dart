import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/ui.dart';
import '../data/fleet_api.dart';
import '../data/fleet_models.dart';
import 'fleet_providers.dart';
import '../../../core/theme/app_icons.dart';

class RouteDetailScreen extends ConsumerWidget {
  const RouteDetailScreen({super.key, required this.routeId});

  final int routeId;

  Future<void> _assign(BuildContext context, WidgetRef ref, RouteInfo route) async {
    final taxis = await ref.read(fleetApiProvider).taxis(status: 'APPROVED');
    final assigned = route.taxis.map((t) => t.taxiId).toSet();
    final candidates = taxis.where((t) => t.operational && !assigned.contains(t.id)).toList();
    if (!context.mounted) return;
    final taxi = await showModalBottomSheet<Taxi>(
      context: context,
      builder: (context) => SafeArea(
        child: candidates.isEmpty
            ? Padding(padding: const EdgeInsets.all(24), child: Text(context.l10n.empty))
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final t in candidates)
                    ListTile(
                      leading: const Icon(AppIcons.localTaxi),
                      title: Text(t.title),
                      onTap: () => Navigator.pop(context, t),
                    ),
                ],
              ),
      ),
    );
    if (taxi == null || !context.mounted) return;
    final ok = await runAction(context, () => ref.read(fleetApiProvider).assignTaxi(routeId, taxi.id));
    if (ok) {
      ref.invalidate(routeProvider(routeId));
      ref.invalidate(taxiRoutesProvider(taxi.id));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final route = ref.watch(routeProvider(routeId));
    return Scaffold(
      appBar: AppBar(
        title: Text(route.value?.name ?? l10n.route),
        actions: [
          if (route.value?.editable == true)
            IconButton(
              tooltip: l10n.editRoute,
              icon: const Icon(AppIcons.pencil),
              onPressed: () => context.push('/fleet/routes/$routeId/edit', extra: route.value),
            ),
        ],
      ),
      body: AsyncBody(
        value: route,
        onRefresh: () => ref.refresh(routeProvider(routeId).future),
        builder: (r) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(child: Text(r.title, style: text.titleMedium)),
                StatusChip(r.status),
              ],
            ),
            const SizedBox(height: 12),
            RouteDirections(stops: r.stops),
            if (r.statusReason != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${l10n.reason}: ${r.statusReason}',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text(l10n.legsAndPrices, style: text.titleMedium)),
                if (r.editable || r.live)
                  TextButton.icon(
                    onPressed: () => context.push('/fleet/routes/$routeId/prices'),
                    icon: const Icon(AppIcons.sellOutlined, size: 18),
                    label: Text(r.editable ? l10n.setPrices : l10n.changePrices),
                  ),
              ],
            ),
            if (r.status == 'PENDING') _Notice(icon: AppIcons.hourglassTop, text: l10n.underReview),
            if (r.live && r.pendingFareChanges > 0)
              _Notice(icon: AppIcons.hourglassTop, text: l10n.pendingChangesInfo(r.pendingFareChanges)),
            const SizedBox(height: 4),
            LegPriceList(route: r),
            const Divider(height: 32),
            Text(l10n.taxis, style: text.titleMedium),
            if (r.taxis.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l10n.empty)),
            for (final t in r.taxis)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(AppIcons.localTaxi),
                title: Text(t.plateNumber),
                trailing: const Icon(AppIcons.chevronRight),
                onTap: () => context.push('/fleet/taxis/${t.taxiId}'),
              ),
            const SizedBox(height: 16),
            if (r.editable) ...[
              if (r.unpricedSubRoutes > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(l10n.priceAllLegs(r.unpricedSubRoutes), style: text.bodySmall),
                ),
              FilledButton(
                onPressed: r.unpricedSubRoutes > 0
                    ? null
                    : () async {
                        final ok = await runAction(context, () => ref.read(fleetApiProvider).submitRoute(routeId));
                        if (ok) {
                          ref.invalidate(routeProvider(routeId));
                          ref.invalidate(routesProvider);
                        }
                      },
                child: Text(l10n.submitForApproval),
              ),
            ],
            if (r.status == 'APPROVED')
              OutlinedButton.icon(
                onPressed: () => _assign(context, ref, r),
                icon: const Icon(AppIcons.add),
                label: Text(l10n.assignTaxi),
              ),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppTheme.lightYellow, borderRadius: BorderRadius.circular(AppTheme.radius)),
    child: Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.navy),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: const TextStyle(color: AppTheme.navy)),
        ),
      ],
    ),
  );
}

String _groupTitle(BuildContext context, LegGroup g) =>
    g.forward ? context.l10n.fromStopTitle(g.from) : context.l10n.fromStopReturn(g.from);

/// The route both ways: start → end through every stop, and back through them in reverse.
class RouteDirections extends StatelessWidget {
  const RouteDirections({super.key, required this.stops});

  final List<String> stops;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    Widget way(IconData icon, String label, List<String> path) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.blue),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: muted, fontSize: 12)),
                const SizedBox(height: 2),
                Text(path.join('  ·  '), style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        children: [
          way(AppIcons.arrowForward, l10n.goingTo(stops.last), stops),
          const Divider(height: 8),
          way(AppIcons.arrowBack, l10n.comingBackTo(stops.first), stops.reversed.toList()),
        ],
      ),
    );
  }
}

/// Every leg with the price passengers pay now and, if any, my price waiting for approval.
class LegPriceList extends StatelessWidget {
  const LegPriceList({super.key, required this.route});

  final RouteInfo route;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in route.subRoutes.grouped()) ...[
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 2),
            child: Text(
              _groupTitle(context, group).toUpperCase(),
              style: text.labelSmall?.copyWith(
                letterSpacing: 0.8,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final s in group.legs)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                s.fullRoute ? AppIcons.swapHoriz : (s.forward ? AppIcons.arrowForward : AppIcons.arrowBack),
              ),
              title: Text('${s.fromName} → ${s.toName}'),
              subtitle: route.live && s.proposedFare != null
                  ? Text(
                      '${l10n.newPrice(money(s.proposedFare))} · ${l10n.awaitingApproval}',
                      style: const TextStyle(color: Color(0xFFB45309), fontWeight: FontWeight.w600),
                    )
                  : null,
              trailing: Text(
                _shown(s) == null ? l10n.notPriced : money(_shown(s)),
                style: TextStyle(fontWeight: FontWeight.w700, color: _shown(s) == null ? AppTheme.warning : null),
              ),
            ),
        ],
      ],
    );
  }

  /// Before approval my price is the route's price; afterwards show what passengers pay now.
  num? _shown(SubRouteInfo s) => route.live ? s.fare : s.latestPrice;
}

/// Enter or change the price of every leg.
class RoutePricesScreen extends ConsumerStatefulWidget {
  const RoutePricesScreen({super.key, required this.routeId});

  final int routeId;

  @override
  ConsumerState<RoutePricesScreen> createState() => _RoutePricesScreenState();
}

class _RoutePricesScreenState extends ConsumerState<RoutePricesScreen> {
  final _form = GlobalKey<FormState>();
  final Map<int, TextEditingController> _fields = {};
  DateTime? _effectiveFrom;
  bool _busy = false;

  /// Prices are entered for the way out; the way back costs the same unless this is on.
  bool? _separateReturn;

  /// The outbound leg a return leg mirrors: D → B pairs with B → D.
  SubRouteInfo? _outboundOf(RouteInfo r, SubRouteInfo back) =>
      r.subRoutes.where((s) => s.forward && s.fromName == back.toName && s.toName == back.fromName).firstOrNull;

  /// On when the route already has a return price that differs from its way out.
  bool _returnDiffers(RouteInfo r) => r.subRoutes.where((s) => !s.forward).any((back) {
    final out = _outboundOf(r, back);
    return out != null && back.latestPrice != null && out.latestPrice != null && back.latestPrice != out.latestPrice;
  });

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _field(SubRouteInfo s) => _fields.putIfAbsent(s.id, () {
    final p = s.latestPrice;
    return TextEditingController(text: p == null ? '' : (p % 1 == 0 ? p.toInt().toString() : p.toString()));
  });

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _effectiveFrom ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _effectiveFrom = picked);
  }

  Future<void> _save(RouteInfo r) async {
    if (!_form.currentState!.validate()) return;
    final l10n = context.l10n;
    final changes = <int, num>{};
    final separate = _separateReturn ?? _returnDiffers(r);
    for (final s in r.subRoutes) {
      // Same price both ways: a return leg takes the price of its way out.
      final source = !s.forward && !separate ? (_outboundOf(r, s) ?? s) : s;
      final value = num.tryParse(_field(source).text.trim());
      if (value == null) continue;
      if (value != s.latestPrice || !r.live) changes[s.id] = value;
    }
    if (changes.isEmpty) {
      showInfo(context, l10n.nothingChanged);
      return;
    }
    setState(() => _busy = true);
    final ok = await runAction(context, () async {
      await ref.read(fleetApiProvider).setFares(widget.routeId, changes, effectiveFrom: r.live ? _effectiveFrom : null);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      ref.invalidate(routeProvider(widget.routeId));
      ref.invalidate(routesProvider);
      showInfo(context, r.live ? l10n.priceChangeSent : l10n.pricesSaved);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final route = ref.watch(routeProvider(widget.routeId));
    return Scaffold(
      appBar: AppBar(title: Text(route.value?.live == true ? l10n.changePrices : l10n.setPrices)),
      body: AsyncBody(
        value: route,
        onRefresh: () => ref.refresh(routeProvider(widget.routeId).future),
        builder: (r) {
          final separate = _separateReturn ?? _returnDiffers(r);
          return Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(r.title, style: text.titleMedium),
                const SizedBox(height: 4),
                Text(r.live ? l10n.priceChangeInfo : l10n.legsInfo, style: text.bodySmall),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: separate,
                  onChanged: (v) => setState(() => _separateReturn = v),
                  title: Text(l10n.separateReturnPrice, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    separate ? l10n.separateReturnPriceOn : l10n.separateReturnPriceOff,
                    style: text.bodySmall,
                  ),
                ),
                for (final group in r.subRoutes.grouped().where((g) => g.forward || separate)) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 20, bottom: 8),
                    child: Text(_groupTitle(context, group), style: text.titleSmall),
                  ),
                  for (final s in group.legs)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${s.fromName} → ${s.toName}',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                if (r.live && s.fare != null) Text(money(s.fare), style: text.bodySmall),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              key: Key('price.${s.id}'),
                              controller: _field(s),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textAlign: TextAlign.end,
                              decoration: InputDecoration(labelText: l10n.priceEtb, isDense: true),
                              validator: (v) {
                                final t = v?.trim() ?? '';
                                if (t.isEmpty) return r.live ? null : l10n.invalidPrice;
                                final n = num.tryParse(t);
                                return n == null || n <= 0 ? l10n.invalidPrice : null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                if (r.live) ...[
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(AppIcons.event),
                    title: Text(l10n.applyFrom),
                    subtitle: Text(
                      _effectiveFrom == null
                          ? l10n.applyWhenApproved
                          : MaterialLocalizations.of(context).formatMediumDate(_effectiveFrom!),
                    ),
                    trailing: _effectiveFrom == null
                        ? const Icon(AppIcons.chevronRight)
                        : IconButton(
                            icon: const Icon(AppIcons.close),
                            onPressed: () => setState(() => _effectiveFrom = null),
                          ),
                    onTap: _pickDate,
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(onPressed: _busy ? null : () => _save(r), child: Text(l10n.save)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class AddRouteScreen extends ConsumerStatefulWidget {
  const AddRouteScreen({super.key, this.initial});

  /// Editing this draft / rejected route instead of creating one.
  final RouteInfo? initial;

  @override
  ConsumerState<AddRouteScreen> createState() => _AddRouteScreenState();
}

class _AddRouteScreenState extends ConsumerState<AddRouteScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _start = TextEditingController();
  final _end = TextEditingController();

  /// Stops between the start and the end, in travel order from the start.
  final List<TextEditingController> _middle = [];
  bool _busy = false;

  bool get _editing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final r = widget.initial;
    if (r != null) {
      _name.text = r.name;
      _start.text = r.stops.first;
      _end.text = r.stops.last;
      _middle.addAll([for (final stop in r.stops.sublist(1, r.stops.length - 1)) TextEditingController(text: stop)]);
    }
    _start.addListener(_refresh);
    _end.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final c in [_name, _start, _end, ..._middle]) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> get _stops => [
    _start.text.trim(),
    for (final c in _middle) c.text.trim(),
    _end.text.trim(),
  ].where((s) => s.isNotEmpty).toList();

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await runAction(context, () async {
      final api = ref.read(fleetApiProvider);
      final body = {
        // Empty name: the API names it "start – end".
        if (_name.text.trim().isNotEmpty) 'name': _name.text.trim(),
        'points': [
          for (final s in _stops) {'name': s},
        ],
      };
      ref.invalidate(routesProvider);
      if (_editing) {
        await api.updateRoute(widget.initial!.id, body);
        ref.invalidate(routeProvider(widget.initial!.id));
        if (mounted) context.pop();
      } else {
        final route = await api.createRoute(body);
        if (mounted) context.pushReplacement('/fleet/routes/${route.id}');
      }
    });
    if (mounted && !ok) setState(() => _busy = false);
  }

  Widget _stopField(TextEditingController c, String label, Widget marker, {VoidCallback? onRemove}) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        SizedBox(width: 32, child: Center(child: marker)),
        const SizedBox(width: 8),
        Expanded(
          child: TextFormField(
            controller: c,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: label),
            validator: (v) => requiredValidator(context, v),
          ),
        ),
        if (onRemove != null) IconButton(icon: const Icon(AppIcons.removeCircleOutline), onPressed: onRemove),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final stops = _stops;
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? l10n.editRoute : l10n.addRoute)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _stopField(_start, l10n.routeStart, const Icon(AppIcons.mapPin, color: AppTheme.success)),
            _stopField(_end, l10n.routeEnd, const Icon(AppIcons.mapPin, color: AppTheme.error)),
            const SizedBox(height: 8),
            Text(l10n.middleStops, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 2),
            Text(l10n.middleStopsHint, style: TextStyle(color: muted, fontSize: 12.5)),
            const SizedBox(height: 10),
            for (var i = 0; i < _middle.length; i++)
              _stopField(
                _middle[i],
                l10n.stopName,
                CircleAvatar(radius: 13, child: Text('${i + 1}', style: const TextStyle(fontSize: 12))),
                onRemove: () => setState(() => _middle.removeAt(i).dispose()),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _middle.add(TextEditingController()..addListener(_refresh))),
                icon: const Icon(AppIcons.add),
                label: Text(l10n.addStop),
              ),
            ),
            if (stops.length >= 2) ...[const SizedBox(height: 8), RouteDirections(stops: stops)],
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: InputDecoration(
                labelText: l10n.routeNameOptional,
                hintText: stops.length >= 2 ? '${stops.first} – ${stops.last}' : 'Addis Ababa – Adama',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _busy ? null : _save, child: Text(l10n.save)),
          ],
        ),
      ),
    );
  }
}
