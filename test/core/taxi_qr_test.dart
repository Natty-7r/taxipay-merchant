import 'package:flutter_test/flutter_test.dart';
import 'package:taxipay_merchant/core/utils/taxi_qr.dart';

const _code = 'Xb3k9QpZm2LqTr7VwY5nAa01';

/// The same text is decoded in the mini app's tests (src/lib/taxi-qr.test.mjs): change both together.
const _sticker =
    'TP1|Xb3k9QpZm2LqTr7VwY5nAa01|00020101021128650032000000000000000000000000000000000108CBETETAA021310001234567895204412153032305802ET5911Abebe Belay6011Addis Ababa6304652A';

void main() {
  test('a taxi QR carries the route code outside and the bank account inside', () {
    expect(taxiQrData(routeCode: _code, bank: 'CBE', accountNumber: '1000 1234 56789', accountHolder: 'Abebe Belay'), _sticker);
  });

  test('an amount makes the EthSwitch QR a one-time one', () {
    String qr(String? amount) => encodeEtSwitchQr(bic: 'CBETETAA', accountNumber: '1000123456789', accountHolder: 'Abebe', amount: amount);
    expect(qr(null), startsWith('000201010211'));
    expect(qr('70.50'), allOf(startsWith('000201010212'), contains('540570.50')));
    expect(() => qr('70.505'), throwsArgumentError);
  });

  test('without a known BIC or a usable account, the QR is the route code alone', () {
    expect(taxiQrData(routeCode: _code), _code);
    expect(taxiQrData(routeCode: _code, bank: 'M-Pesa', accountNumber: '0711223344', accountHolder: 'Abebe'), _code);
    expect(taxiQrData(routeCode: _code, bank: 'CBE', accountNumber: '', accountHolder: 'Abebe'), _code);
    expect(taxiQrData(routeCode: _code, bank: 'CBE', accountNumber: '1' * 50, accountHolder: 'Abebe'), _code);
  });

  test('long and Amharic names fit the 25 characters allowed', () {
    expect(encodeEtSwitchQr(bic: 'CBETETAA', accountNumber: '1000123456789', accountHolder: 'A' * 40), contains('5925${'A' * 25}60'));
    expect(encodeEtSwitchQr(bic: 'CBETETAA', accountNumber: '1000123456789', accountHolder: 'አበበ በላይ'), contains('5907አበበ በላይ60'));
  });
}
