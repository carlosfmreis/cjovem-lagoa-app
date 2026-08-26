import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/models/fatura.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      body: MobileScanner(
        controller: _controller,
        fit: BoxFit.cover,
        scanWindow: Rect.fromCenter(
          center: MediaQuery.sizeOf(context).center(Offset.zero),
          width: 300,
          height: 300,
        ),
        overlayBuilder: (context, constraints) {
          constraints.biggest.height;
          return Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                child: Container(
                  width: size.width,
                  height: (size.height - 300) / 2,
                  color: Colors.black.withAlpha((255 * 0.7).floor()),
                ),
              ),
              // Bottom bar
              Positioned(
                bottom: 0,
                left: 0,
                child: Container(
                  width: size.width,
                  height: (size.height - 300) / 2,
                  color: Colors.black.withAlpha((255 * 0.7).floor()),
                ),
              ),
              // Left bar
              Positioned(
                top: (size.height - 300) / 2,
                left: 0,
                child: Container(
                  width: (size.width - 300) / 2,
                  height: 300,
                  color: Colors.black.withAlpha((255 * 0.7).floor()),
                ),
              ),
              // Right bar
              Positioned(
                top: (size.height - 300) / 2,
                right: 0,
                child: Container(
                  width: (size.width - 300) / 2,
                  height: 300,
                  color: Colors.black.withAlpha((255 * 0.7).floor()),
                ),
              ),
              // Content
              Align(
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 32,
                  children: [
                    Text(
                      'Aponta a câmera para\no Código que está\na fatura',
                      textAlign: TextAlign.center,
                      style: AppTextStyle.body(color: Colors.white),
                    ),
                    SizedBox(
                      width: 300,
                      height: 300,
                    ),
                    GestureDetector(
                      onTap: () {
                        navigatorKey.currentState?.pop();
                      },
                      child: SizedBox(
                        width: 60,
                        height: 60,
                        child: Image.asset(
                          'assets/icons/camera_close.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ],
          );
        },
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            if (barcode.rawValue != null) {
              _controller.stop();
              navigatorKey.currentState
                  ?.pop(Fatura.fromString(barcode.rawValue!));
              break;
            }
          }
        },
      ),
    );
  }
}
