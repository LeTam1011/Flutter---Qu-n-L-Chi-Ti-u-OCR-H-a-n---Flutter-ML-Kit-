import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';

import '../core/app_theme.dart';
import '../data/expense_database.dart';
import '../services/receipt_parser.dart';
import '../services/receipt_scanner.dart';
import 'review_page.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({required this.camera, required this.database, super.key});
  final CameraDescription camera;
  final ExpenseDatabase database;

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  late final CameraController _controller;
  late final Future<void> _ready;
  bool _busy = false;
  bool _flash = false;
  Offset? _focusPoint;

  @override
  void initState() {
    super.initState();
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.veryHigh,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    _ready = _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _toggleFlash() async {
    _flash = !_flash;
    await _controller.setFlashMode(_flash ? FlashMode.torch : FlashMode.off);
    if (mounted) setState(() {});
  }

  Future<void> _focus(TapDownDetails details, BoxConstraints box) async {
    final point = Offset(
      details.localPosition.dx / box.maxWidth,
      details.localPosition.dy / box.maxHeight,
    );
    await _controller.setFocusPoint(point);
    await _controller.setExposurePoint(point);
    setState(() => _focusPoint = details.localPosition);
  }

  Future<void> _capture() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _ready;
      final photo = await _controller.takePicture();
      if (_flash) await _controller.setFlashMode(FlashMode.off);
      if (!mounted) return;
      final crop = await ImageCropper().cropImage(
        sourcePath: photo.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Cắt hóa đơn',
            toolbarColor: AppTheme.green,
            toolbarWidgetColor: Colors.white,
            lockAspectRatio: false,
          ),
          IOSUiSettings(title: 'Cắt hóa đơn'),
        ],
      );
      if (crop == null) return;
      final scan = await ReceiptScanner().recognize(crop.path);
      final parsed = ReceiptParser().parse(scan.text);
      if (!mounted) return;
      final saved = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => ReviewPage(
            parsed: parsed,
            rawText: scan.text,
            imagePath: scan.cachedImagePath,
            database: widget.database,
          ),
        ),
      );
      if (saved == true && mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể xử lý ảnh: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder<void>(
        future: _ready,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }
          return Stack(
            fit: StackFit.expand,
            children: [
              LayoutBuilder(
                builder: (context, box) => GestureDetector(
                  onTapDown: (details) => _focus(details, box),
                  child: CameraPreview(_controller),
                ),
              ),
              const _CropOverlay(),
              if (_focusPoint case final point?)
                Positioned(
                  left: point.dx - 24,
                  top: point.dy - 24,
                  child: const Icon(Icons.filter_center_focus, color: Colors.amber, size: 48),
                ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton.filled(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                        IconButton.filled(
                          onPressed: _toggleFlash,
                          icon: Icon(_flash ? Icons.flash_on : Icons.flash_off),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 32,
                right: 32,
                bottom: 42,
                child: Column(
                  children: [
                    const Text(
                      'Đặt hóa đơn trong khung và chạm để lấy nét',
                      style: TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    GestureDetector(
                      onTap: _capture,
                      child: Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(color: AppTheme.green, width: 7),
                        ),
                        child: _busy
                            ? const Padding(
                                padding: EdgeInsets.all(18),
                                child: CircularProgressIndicator(),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CropOverlay extends StatelessWidget {
  const _CropOverlay();
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Center(
          child: AspectRatio(
            aspectRatio: 0.68,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 34, vertical: 110),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ),
      );
}

