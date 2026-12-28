import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/taxi_qr.dart';
import '../../auth/presentation/session_controller.dart';
import '../data/fleet_api.dart';
import '../data/fleet_models.dart';

final taxisProvider = FutureProvider.autoDispose<List<Taxi>>((ref) => ref.watch(fleetApiProvider).taxis());

final taxiProvider = FutureProvider.autoDispose.family<Taxi, int>((ref, id) => ref.watch(fleetApiProvider).taxi(id));

final driversProvider = FutureProvider.autoDispose<List<Driver>>((ref) => ref.watch(fleetApiProvider).drivers());

final routesProvider = FutureProvider.autoDispose<List<RouteInfo>>((ref) => ref.watch(fleetApiProvider).routes());

final routeProvider =
    FutureProvider.autoDispose.family<RouteInfo, int>((ref, id) => ref.watch(fleetApiProvider).route(id));

final seatTemplatesProvider =
    FutureProvider.autoDispose<List<SeatTemplate>>((ref) => ref.watch(fleetApiProvider).seatTemplates());

/// Routes a taxi is assigned to.
final taxiRoutesProvider =
    FutureProvider.autoDispose.family<List<RouteInfo>, int>((ref, taxiId) => ref.watch(fleetApiProvider).routes(taxiId: taxiId));

/// The QR value of an approved taxi.
final taxiQrProvider = FutureProvider.autoDispose.family<TaxiQr, int>((ref, id) => ref.watch(fleetApiProvider).qr(id));

/// What to draw for a taxi's route code: the owner's bank account goes in with it when we know the
/// bank's BIC. Drivers can't read the account, so theirs is the route code alone.
final taxiQrDataProvider = Provider.autoDispose.family<String, String>((ref, routeCode) {
  final payout = ref.watch(sessionProvider).value?.merchant?.payout;
  return taxiQrData(
    routeCode: routeCode,
    bank: payout?.provider,
    accountNumber: payout?.accountNumber,
    accountHolder: payout?.accountName,
  );
});
