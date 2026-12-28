import 'dart:convert';

/// The QR on a taxi has two layers:
///
///   TP1|route code|EthSwitch QR
///
/// Ours outside says which taxi it is; inside is a standard EthSwitch (EMVCo) QR with the owner's
/// bank account. The mini app reads both back (src/lib/taxi-qr.ts there: keep the two in step).

/// Marks a two-layer Taxi Pay QR, and its version.
const taxiQrPrefix = 'TP1';

/// EthSwitch's scheme id (tag 28-00). PLACEHOLDER: the zeros from EthSwitch's own QR guide, until
/// they give Taxi Pay a real one. Bank apps may refuse the QR before then.
const etSwitchGuid = '00000000000000000000000000000000';

/// BICs by the bank's name on the payout screen. Only codes checked against a public source: a wrong
/// one could send money to another bank. Add the rest from EthSwitch's list.
const bankBics = {
  'CBE': 'CBETETAA',
  'Bank of Abyssinia': 'ABYSETAA',
};

/// Inner layer: the EthSwitch QR text that pays this account. Without an [amount] it can be paid
/// again and again (a sticker); with one it is for a single payment.
String encodeEtSwitchQr({required String bic, required String accountNumber, required String accountHolder, String? amount}) {
  final account = accountNumber.replaceAll(RegExp(r'\s'), '');
  final holder = accountHolder.trim();
  if (bic.isEmpty || account.isEmpty || holder.isEmpty) throw ArgumentError('The bank, account number and name are all needed');
  if (amount != null && !RegExp(r'^(?=.{1,13}$)\d+(\.\d{1,2})?$').hasMatch(amount)) throw ArgumentError.value(amount, 'amount');

  final body = [
    _entry('00', '01'),
    _entry('01', amount == null ? '11' : '12'), // 11 = reusable, 12 = one payment
    _entry('28', _entry('00', etSwitchGuid) + _entry('01', bic) + _entry('02', account)),
    _entry('52', '4121'), // taxis
    _entry('53', '230'), // ETB
    if (amount != null) _entry('54', amount),
    _entry('58', 'ET'),
    _entry('59', holder.length > 25 ? holder.substring(0, 25).trim() : holder),
    _entry('60', 'Addis Ababa'),
    '6304',
  ].join();
  return body + _crc16(body);
}

/// Outer layer: the taxi's [routeCode] (what its QR held on its own before) around an EthSwitch QR.
String encodeTaxiQr({required String routeCode, required String etSwitchQr}) {
  if (!RegExp(r'^[A-Za-z0-9_-]{8,32}$').hasMatch(routeCode)) throw ArgumentError.value(routeCode, 'routeCode');
  return '$taxiQrPrefix|$routeCode|$etSwitchQr';
}

/// What to draw for a taxi: both layers when the owner's bank has a known BIC, else the route code
/// alone, which the mini app reads too.
String taxiQrData({required String routeCode, String? bank, String? accountNumber, String? accountHolder}) {
  final bic = bankBics[bank?.trim()];
  final account = (accountNumber ?? '').replaceAll(RegExp(r'\s'), '');
  final holder = (accountHolder ?? '').trim();
  if (bic == null || holder.isEmpty || !RegExp(r'^[A-Za-z0-9]{4,34}$').hasMatch(account)) return routeCode;
  return encodeTaxiQr(
    routeCode: routeCode,
    etSwitchQr: encodeEtSwitchQr(bic: bic, accountNumber: account, accountHolder: holder),
  );
}

/// Tag, two-digit length, value.
String _entry(String tag, String value) {
  if (value.length > 99) throw ArgumentError('Tag $tag is longer than 99 characters');
  return '$tag${value.length.toString().padLeft(2, '0')}$value';
}

/// CRC-16/CCITT-FALSE as 4 upper-case hex digits.
String _crc16(String text) {
  var crc = 0xFFFF;
  for (final byte in utf8.encode(text)) {
    crc ^= byte << 8;
    for (var bit = 0; bit < 8; bit++) {
      crc = (crc & 0x8000 != 0 ? (crc << 1) ^ 0x1021 : crc << 1) & 0xFFFF;
    }
  }
  return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
}
