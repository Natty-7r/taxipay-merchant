import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../utils/taxi_qr.dart';

/// A taxi's QR with the Taxi Pay logo in the middle. One that also holds the bank account is much
/// longer, so it gets less error correction and a smaller logo: bigger dots, easier to scan.
class TaxiQrImage extends StatelessWidget {
  const TaxiQrImage({super.key, required this.data, required this.size, required this.color});

  final String data;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final long = data.startsWith('$taxiQrPrefix|');
    return QrImageView(
      data: data,
      size: size,
      padding: EdgeInsets.zero,
      errorCorrectionLevel: long ? QrErrorCorrectLevel.M : QrErrorCorrectLevel.H,
      eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: color),
      dataModuleStyle: QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: color),
      embeddedImage: const AssetImage('assets/brand/mark.png'),
      embeddedImageStyle: QrEmbeddedImageStyle(size: Size.square(size * (long ? 0.14 : 0.2))),
    );
  }
}
