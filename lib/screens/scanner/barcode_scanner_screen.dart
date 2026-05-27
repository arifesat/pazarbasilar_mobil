import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../providers/batch_provider.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/app_back_handler.dart';

/// Barcode scanner screen
class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  // Minimum interval before the same code is accepted again. Prevents the
  // scanner from firing 5–10 detections for one physical barcode in a single
  // shake of the hand, and from re-triggering immediately after "Tekrar Tara".
  static const Duration _scanCooldown = Duration(milliseconds: 1500);

  MobileScannerController? _controller;
  bool _isProcessing = false;
  bool _hasPermission = true;
  String? _lastScannedCode;
  DateTime? _lastScanAt;

  @override
  void initState() {
    super.initState();
    _initializeScanner();
  }

  void _initializeScanner() {
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _onBarcodeDetected(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final barcode = barcodes.first;
    final code = barcode.rawValue;

    if (code == null || code.isEmpty) return;

    // Debounce: if the same code fires inside the cooldown window, ignore it.
    // Different codes are accepted immediately so the user can scan two
    // separate batches in quick succession.
    final now = DateTime.now();
    if (code == _lastScannedCode &&
        _lastScanAt != null &&
        now.difference(_lastScanAt!) < _scanCooldown) {
      return;
    }

    setState(() {
      _isProcessing = true;
      _lastScannedCode = code;
      _lastScanAt = now;
    });

    // Stop scanning while processing
    await _controller?.stop();

    // Look up the batch by barcode
    final batch = await context.read<BatchProvider>().getBatchByBarcode(code);

    if (mounted) {
      if (batch != null) {
        // Navigate to batch detail
        context.pushReplacement('/batches/${batch.id}');
      } else {
        // Show not found dialog
        _showNotFoundDialog(code);
      }
    }
  }

  void _showNotFoundDialog(String code) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber, color: Colors.orange),
            SizedBox(width: 8),
            Text('Bulunamadı'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bu barkoda ait parti bulunamadı:'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                code,
                style: const TextStyle(fontFamily: 'monospace'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resumeScanning();
            },
            child: const Text('Tekrar Tara'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop();
            },
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  Future<void> _resumeScanning() async {
    setState(() {
      _isProcessing = false;
      _lastScannedCode = null;
      _lastScanAt = null; // cooldown reset — same code can be re-scanned
    });
    await _controller?.start();
  }

  void _toggleTorch() {
    _controller?.toggleTorch();
  }

  void _switchCamera() {
    _controller?.switchCamera();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (!_hasPermission) {
      return AppBackHandler(
        child: Scaffold(
          appBar: AppBar(title: const Text('Barkod Tara')),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.camera_alt_outlined, size: 64),
                const SizedBox(height: 16),
                const Text('Kamera izni gerekli'),
                const SizedBox(height: 8),
                const Text(
                  'Barkod taramak için kamera iznine ihtiyacımız var',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _hasPermission = true;
                    });
                    _initializeScanner();
                  },
                  child: const Text('İzin Ver'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AppBackHandler(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Barkod Tara'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            tooltip: 'Flaş',
            onPressed: _toggleTorch,
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            tooltip: 'Kamera Değiştir',
            onPressed: _switchCamera,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Scanner
          if (_controller != null)
            MobileScanner(
              controller: _controller!,
              onDetect: _onBarcodeDetected,
              errorBuilder: (context, error, child) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Kamera başlatılamadı',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        error.errorDetails?.message ?? 'Bilinmeyen hata',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                );
              },
            ),

          // Scanning overlay
          if (!_isProcessing)
            Center(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: theme.colorScheme.primary,
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.qr_code_scanner,
                      size: 48,
                      color: theme.colorScheme.primary.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Barkodu çerçeve içine alın',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        shadows: [
                          const Shadow(
                            color: Colors.black,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Processing overlay
          if (_isProcessing)
            Container(
              color: Colors.black.withValues(alpha: 0.7),
              child: const Center(
                child: LoadingWidget(
                  message: 'Parti aranıyor...',
                  color: Colors.white,
                ),
              ),
            ),

          // Bottom help text
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Zeytin partisine ait barkodu tarayarak bilgilerine erişebilirsiniz',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
