import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../controllers/app_preferences_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/diagnosis_result.dart';
import '../services/advisory_service.dart';
import '../services/chat_service.dart';
import '../services/classifier_service.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_controls.dart';
import 'report_detail_screen.dart';

/// Live camera scanner with a 1:1 leaf framing guide, collapsible 3-step guide,
/// flash toggle, and gallery picker.
class ScanScreen extends StatefulWidget {
  final AppPreferencesController preferences;
  final ClassifierService classifierService;
  final AdvisoryService advisoryService;
  final StorageService storageService;
  final ChatService chatService;
  final VoiceService voiceService;
  final String? userId;
  final bool isActive;
  final ValueChanged<DiagnosisResult>? onDiagnosisSaved;
  final ValueChanged<DiagnosisResult>? onAskAssistant;

  const ScanScreen({
    super.key,
    required this.preferences,
    required this.classifierService,
    required this.advisoryService,
    required this.storageService,
    required this.chatService,
    required this.voiceService,
    this.userId,
    required this.isActive,
    this.onDiagnosisSaved,
    this.onAskAssistant,
  });

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  final ImagePicker _picker = ImagePicker();
  bool _initializingCamera = true;
  bool _isProcessing = false;
  bool _torchOn = false;
  bool _tipsExpanded = false;
  String? _cameraError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.isActive) {
      _initCamera();
    } else {
      _initializingCamera = false;
    }
  }

  @override
  void didUpdateWidget(covariant ScanScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        if (_controller == null && !_initializingCamera) {
          _initCamera();
        }
      } else {
        _releaseCamera();
      }
    }
  }

  Future<void> _releaseCamera() async {
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      if (_torchOn) {
        try {
          await controller.setFlashMode(FlashMode.off);
        } catch (_) {}
      }
      await controller.dispose();
    }
    if (mounted) {
      setState(() {
        _torchOn = false;
        _initializingCamera = false;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      controller.dispose();
      _controller = null;
    } else if (state == AppLifecycleState.resumed && widget.isActive) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    if (!mounted) return;
    setState(() {
      _initializingCamera = true;
      _cameraError = null;
    });

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (!mounted) return;
        setState(() {
          _initializingCamera = false;
          _cameraError = '';
        });
        return;
      }

      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await controller.initialize();
      await controller.setFlashMode(FlashMode.off);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _torchOn = false;
        _initializingCamera = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initializingCamera = false;
        _cameraError = e.toString();
      });
    }
  }

  Future<void> _toggleFlash() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      final next = !_torchOn;
      await controller.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      if (mounted) {
        setState(() => _torchOn = next);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Flash unavailable on this camera.')),
        );
      }
    }
  }

  Future<void> _captureAndClassify() async {
    final controller = _controller;
    if (_isProcessing ||
        controller == null ||
        !controller.value.isInitialized) {
      return;
    }

    setState(() => _isProcessing = true);
    try {
      final captured = await controller.takePicture();
      if (_torchOn) {
        await controller.setFlashMode(FlashMode.off);
        _torchOn = false;
      }
      await _processImagePath(captured.path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Capture failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _pickFromGallery() async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 95,
      );
      if (picked == null) {
        return;
      }
      await _processImagePath(picked.path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gallery selection failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<String> _persistScanImage(String sourcePath) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final scansDir = Directory('${docsDir.path}${Platform.pathSeparator}scans');
    if (!await scansDir.exists()) {
      await scansDir.create(recursive: true);
    }
    final filename = 'leaf_${DateTime.now().microsecondsSinceEpoch}.jpg';
    final destPath = '${scansDir.path}${Platform.pathSeparator}$filename';
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  Future<void> _processImagePath(String rawPath) async {
    final savedPath = await _persistScanImage(rawPath);
    final rawResult = await widget.classifierService.classifyImageFile(savedPath);
    final result = rawResult.copyWith(userId: widget.userId);

    if (!mounted) return;

    if (result.confidence >= DiagnosisResult.confidenceThreshold) {
      await widget.storageService.saveDiagnosis(result, userId: widget.userId);
      widget.onDiagnosisSaved?.call(result);
      if (!mounted) return;
      await _openReportDetail(result);
    } else {
      await _showRetakeBottomSheet(result);
    }
  }

  Future<void> _openReportDetail(DiagnosisResult result) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportDetailScreen(
          result: result,
          preferences: widget.preferences,
          classifierService: widget.classifierService,
          advisoryService: widget.advisoryService,
          storageService: widget.storageService,
          chatService: widget.chatService,
          voiceService: widget.voiceService,
          onAskAssistant: widget.onAskAssistant,
          onResultUpdated: widget.onDiagnosisSaved,
        ),
      ),
    );
  }

  Future<void> _showRetakeBottomSheet(DiagnosisResult result) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final pct = (result.confidence * 100).toStringAsFixed(1);

    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: scheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.warningAmber.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.center_focus_weak_rounded,
                      color: AppTheme.warningAmber,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.uncertainTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.uncertainSubtitle(pct, result.predictedClass),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _TipRow(
                icon: Icons.wb_sunny_outlined,
                text: l10n.uncertainTip1,
              ),
              const SizedBox(height: 10),
              _TipRow(
                icon: Icons.crop_free_rounded,
                text: l10n.uncertainTip2,
              ),
              const SizedBox(height: 10),
              _TipRow(
                icon: Icons.pan_tool_alt_outlined,
                text: l10n.uncertainTip3,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => Navigator.of(sheetCtx).pop(),
                icon: const Icon(Icons.camera_alt_rounded),
                label: Text(l10n.retakePhoto),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  _openReportDetail(result);
                },
                child: Text(
                  l10n.inspectAnyway,
                  style: TextStyle(color: scheme.secondary),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: l10n.flashToggleTooltip,
            onPressed: _controller?.value.isInitialized == true
                ? _toggleFlash
                : null,
            icon: Icon(
              _torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              color: _torchOn
                  ? AppTheme.warningAmber
                  : Theme.of(context).hintColor,
            ),
          ),
          AppBarControls(preferences: widget.preferences),
        ],
      ),
      body: Column(
        children: [
          _buildCollapsibleTipsStrip(l10n, scheme),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  color: Colors.black,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildCameraLayer(l10n),
                      _buildSquareFramingGuide(l10n, scheme),
                      if (_isProcessing)
                        Container(
                          color: Colors.black.withValues(alpha: 0.65),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(
                                  color: scheme.primary,
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  l10n.analyzingLeaf,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isProcessing ? null : _pickFromGallery,
                    icon: const Icon(Icons.photo_library_rounded),
                    label: Text(l10n.pickFromGallery),
                  ),
                ),
                const SizedBox(width: 14),
                GestureDetector(
                  onTap: (_controller?.value.isInitialized == true &&
                          !_isProcessing)
                      ? _captureAndClassify
                      : null,
                  child: Opacity(
                    opacity: (_controller?.value.isInitialized == true &&
                            !_isProcessing)
                        ? 1.0
                        : 0.45,
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: scheme.primary,
                          width: 3.5,
                        ),
                        color: scheme.surface,
                      ),
                      padding: const EdgeInsets.all(5),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: scheme.primary,
                        ),
                        child: Icon(
                          Icons.camera_alt_rounded,
                          color: scheme.onPrimary,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollapsibleTipsStrip(
    AppLocalizations l10n,
    ColorScheme scheme,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _tipsExpanded = !_tipsExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.tips_and_updates_rounded,
                    color: scheme.secondary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.scanTipsTitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(
                    _tipsExpanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: Theme.of(context).hintColor,
                  ),
                ],
              ),
            ),
          ),
          if (_tipsExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Column(
                children: [
                  _MiniStepRow(
                    icon: Icons.wb_sunny_outlined,
                    text: l10n.scanTipStep1,
                  ),
                  const SizedBox(height: 6),
                  _MiniStepRow(
                    icon: Icons.crop_free_rounded,
                    text: l10n.scanTipStep2,
                  ),
                  const SizedBox(height: 6),
                  _MiniStepRow(
                    icon: Icons.touch_app_outlined,
                    text: l10n.scanTipStep3,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCameraLayer(AppLocalizations l10n) {
    if (_initializingCamera) {
      return Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    }

    if (_cameraError != null ||
        _controller == null ||
        !_controller!.value.isInitialized) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.no_photography_rounded,
                color: Colors.white70,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.cameraUnavailable,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _initCamera,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l10n.retryCamera),
              ),
            ],
          ),
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: _controller!.value.previewSize?.height ?? 1,
        height: _controller!.value.previewSize?.width ?? 1,
        child: CameraPreview(_controller!),
      ),
    );
  }

  Widget _buildSquareFramingGuide(AppLocalizations l10n, ColorScheme scheme) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final boxSize =
              (constraints.maxWidth < constraints.maxHeight
                  ? constraints.maxWidth
                  : constraints.maxHeight) *
              0.76;

          return Stack(
            children: [
              Center(
                child: Container(
                  width: boxSize,
                  height: boxSize,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: 0.9),
                      width: 2.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        spreadRadius: 900,
                      ),
                    ],
                  ),
                  child: CustomPaint(
                    painter: _CornerBracketsPainter(color: scheme.secondary),
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 14,
                right: 14,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      l10n.scanGuideBanner,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MiniStepRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MiniStepRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 13.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _TipRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _TipRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

class _CornerBracketsPainter extends CustomPainter {
  final Color color;

  _CornerBracketsPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const len = 24.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset.zero, const Offset(len, 0), paint);
    canvas.drawLine(Offset.zero, const Offset(0, len), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - len, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), paint);
    canvas.drawLine(Offset(0, size.height), Offset(len, size.height), paint);
    canvas.drawLine(Offset(0, size.height), Offset(0, size.height - len), paint);
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width - len, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width, size.height - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerBracketsPainter oldDelegate) =>
      oldDelegate.color != color;
}
