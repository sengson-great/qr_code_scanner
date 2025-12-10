import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:share_plus/share_plus.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool _isDialogOpen = false;
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    returnImage: true,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan QR Code")),
      body: MobileScanner(
        controller: _controller,
        onDetect: (capture) async {
          if (_isDialogOpen) return;

          // This is a List<Barcode>
          final barcodes = capture.barcodes;
          // This is a List<Image>
          final image = capture.image;

          if (barcodes.isEmpty) return;

          final barcodeValue = barcodes.first.rawValue ?? "";

          _isDialogOpen = true;

          // STOP the active camera
          await _controller.stop();

          if (!mounted) return;

          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => _buildScanDialog(barcodeValue, image),
          ).then((_) async {
            _isDialogOpen = false;
            await _controller.start(); // RESTART camera
          });
        },
      ),
    );
  }

  Widget _buildScanDialog(String barcodeValue, Uint8List? image) {
    return AlertDialog(
      title: const Text("QR Code Scanned"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () => _shareLink(barcodeValue, context),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.link, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        barcodeValue,
                        style: const TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: barcodeValue));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Copied to clipboard!'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy URL'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _shareLink(barcodeValue, context),
                    icon: const Icon(Icons.share),
                    label: const Text('Open Link'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
            if (image != null) ...[
              const SizedBox(height: 16),
              const Text("Captured Image:"),
              const SizedBox(height: 8),
              Image(image: MemoryImage(image)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
  Future<void> _shareLink(String url, BuildContext context) async {
    try {
      // Use ShareParams with text parameter
      await SharePlus.instance.share(
        ShareParams(
          text: url,
          subject: 'QR Code scanned', // subject is inside ShareParams
        ),
      );
      // Close dialog after sharing
      if (context.mounted) {
        Navigator.pop(context);
        _isDialogOpen = false;
      }
    } catch (e) {
      debugPrint('Error sharing: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}