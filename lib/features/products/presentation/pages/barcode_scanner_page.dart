import "package:flutter/material.dart";
import "package:mobile_scanner/mobile_scanner.dart";

class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({super.key});

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  bool _barcodeDetected = false;

  void _onDetect(BarcodeCapture capture) {
    if (_barcodeDetected || capture.barcodes.isEmpty) {
      return;
    }

    final barcode = capture.barcodes.first.rawValue;

    if (barcode == null || barcode.isEmpty) {
      return;
    }

    _barcodeDetected = true;

    Navigator.of(context).pop(barcode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Escanear código de barras")),
      body: Stack(
        children: [
          MobileScanner(onDetect: _onDetect),

          Center(
            child: Container(
              width: 280,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.greenAccent, width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),

          Positioned(
            left: 20,
            right: 20,
            bottom: 40,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "Posicione o código de barras dentro do quadro.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
