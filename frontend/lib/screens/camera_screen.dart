import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:frontend/reminders/reminder_list_screen.dart';
import 'package:frontend/reminders/reminder_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:frontend/core/user_session.dart';
import 'package:frontend/l10n/app_localizations.dart';
import '../moldels/prediction_response.dart';
import '../services/prediction_service.dart';
import 'nutrition_screen.dart';

class CameraScreen extends StatefulWidget {
  final CameraDescription camera;

  const CameraScreen({super.key, required this.camera});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool isScanning = false;

  PredictionResponse? result;
  Uint8List? imageBytes;
  File? imageFile;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    if (!UserSession.cameraEnabled) {
      _handleCameraDenied();
      return;
    }

    _initializeCamera();
  }

  void _handleCameraDenied() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final tr = AppLocalizations.of(context)!;

      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr.cameraPermissionDenied)));
    });
  }

  void _initializeCamera() {
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    _controller!
        .initialize()
        .then((_) {
          if (!mounted) return;
          setState(() => _isInitialized = true);
        })
        .catchError((e) {
          if (!mounted) return;
          final tr = AppLocalizations.of(context)!;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('${tr.error}: $e')));
        });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> startScan() async {
    final tr = AppLocalizations.of(context)!;

    if (!_isInitialized || isScanning || _controller == null) return;

    setState(() {
      isScanning = true;
      result = null;
      imageBytes = null;
    });

    try {
      final XFile xfile = await _controller!.takePicture();
      final Uint8List bytes = await xfile.readAsBytes();

      final PredictionResponse prediction =
          await PredictionService.predictImageBytes(
            bytes: bytes,
            filename: xfile.name,
          );

      if (!mounted) return;

      setState(() {
        imageBytes = bytes;
        result = prediction;
        isScanning = false;
      });

      _showResultSheet();
    } catch (e) {
      if (!mounted) return;

      setState(() => isScanning = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${tr.errorWhileScanning}: $e')));
    }
  }

  Future<void> uploadFromGallery() async {
    final tr = AppLocalizations.of(context)!;

    if (isScanning) return;

    setState(() {
      isScanning = true;
      result = null;
      imageBytes = null;
    });

    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (picked == null) {
        setState(() => isScanning = false);
        return;
      }

      final Uint8List bytes = await picked.readAsBytes();

      final PredictionResponse prediction =
          await PredictionService.predictImageBytes(
            bytes: bytes,
            filename: picked.name,
          );

      if (!mounted) return;

      setState(() {
        imageBytes = bytes;
        result = prediction;
        isScanning = false;
      });

      _showResultSheet();
    } catch (e) {
      if (!mounted) return;

      setState(() => isScanning = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${tr.errorWhileUploading} $e')));
    }
  }

  void _showResultSheet() {
    final tr = AppLocalizations.of(context)!;

    if (result == null) return;

    final String fruit = result!.fruitType;
    final String? dateType = result!.dateType;
    final String? ripeness = result!.ripeness;
    final bool isUnknown = result!.isUnknown;

    final bool isFarmer = UserSession.role.toLowerCase() == "farmer";

    final bool canSetReminder =
        isFarmer && ripeness != null && ripeness.toLowerCase() == "unripe";

    String displayName = fruit;
    if (dateType != null && dateType.trim().isNotEmpty) {
      displayName = "$fruit ($dateType)";
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 60,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                _formatLabel(displayName),
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  Icon(
                    ripeness == null
                        ? Icons.help_outline_rounded
                        : ripeness.toLowerCase() == "unripe"
                        ? Icons.warning_amber_rounded
                        : ripeness.toLowerCase() == "overripe"
                        ? Icons.error_outline_rounded
                        : Icons.check_circle_rounded,
                    size: 22,
                    color: ripeness == null
                        ? Colors.grey
                        : ripeness.toLowerCase() == "unripe"
                        ? const Color(0xFFFFA000)
                        : ripeness.toLowerCase() == "overripe"
                        ? Colors.red
                        : Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      ripeness != null
                          ? "${tr.status}: ${_formatLabel(ripeness)}"
                          : tr.ripenessNotAvailable,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              if (isUnknown)
                Center(
                  child: Text(
                    tr.unableDetectingFruitClearly,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFFFA000),
                      side: const BorderSide(color: Color(0xFFFFA000)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.pop(context);

                      if (isFarmer) {
                        if (canSetReminder) {
                          final saved = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReminderScreen(
                                fruitName: displayName,
                                imageBytes: imageBytes,
                                imageFile: imageFile,
                              ),
                            ),
                          );

                          if (saved == true && mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ReminderListScreen(),
                              ),
                            );
                          }
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ReminderListScreen(),
                            ),
                          );
                        }
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NutritionScreen(
                              prediction: result!,
                              imageBytes: imageBytes,
                            ),
                          ),
                        );
                      }
                    },
                    child: Text(
                      isFarmer
                          ? canSetReminder
                                ? tr.setReminder
                                : tr.viewReminders
                          : tr.seeDetailInformation,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _formatLabel(String value) {
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1);
        })
        .join(' ');
  }

  Widget _actionButton({
    required IconData icon,
    required String text,
    required bool enabled,
  }) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: enabled ? const Color(0xFFFFA000) : Colors.grey[700],
        borderRadius: BorderRadius.circular(30),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleIcon(IconData icon) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;

    if (!_isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final size = MediaQuery.of(context).size;
    final frameWidth = size.width * 0.7;
    final frameHeight = frameWidth * 1.3;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            SizedBox.expand(child: CameraPreview(_controller!)),

            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.4),
                    Colors.transparent,
                    Colors.black.withOpacity(0.5),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            Positioned(
              top: 8,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: _circleIcon(Icons.arrow_back_ios_new_rounded),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Center(
                      child: Text(
                        tr.scan,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(tr.placeFruitInsideFrame)),
                      );
                    },
                    child: _circleIcon(Icons.info_outline),
                  ),
                ],
              ),
            ),

            Align(
              alignment: Alignment.center,
              child: Container(
                width: frameWidth,
                height: frameHeight,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
                child: Stack(
                  children: [
                    if (result != null)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _formatLabel(result!.fruitType),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    if (isScanning)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          height: frameHeight * 0.35,
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(18),
                            ),
                            color: const Color(0xFFFFA000).withOpacity(0.35),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            Positioned(
              left: 24,
              right: 24,
              bottom: 40,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: isScanning ? null : startScan,
                      child: _actionButton(
                        icon: Icons.camera_alt_rounded,
                        text: isScanning ? tr.scanning : tr.scan,
                        enabled: !isScanning,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: isScanning ? null : uploadFromGallery,
                      child: _actionButton(
                        icon: Icons.upload_rounded,
                        text: tr.upload,
                        enabled: !isScanning,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (isScanning) const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
