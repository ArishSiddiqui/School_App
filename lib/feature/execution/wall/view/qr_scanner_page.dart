import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/custom/custom.dart';

class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  late MobileScannerController _controller;

  @override
  initState() {
    super.initState();
    _controller = MobileScannerController();
  }

  @override
  dispose() {
    super.dispose();
    _controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true, title: ""),
      body: MobileScanner(
        controller: _controller,
        onDetect: (barcode) {
          _controller.pause();
          final String code = barcode.barcodes.first.rawValue ?? "";
          Head.back(code);
        },
      ),
    );
  }
}
