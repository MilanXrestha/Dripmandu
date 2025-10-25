import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:crop_image/crop_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quick_cart/core/theme/app_colors_extension.dart';

class CustomCropperScreen extends StatefulWidget {
  final File imageFile;

  const CustomCropperScreen({super.key, required this.imageFile});

  @override
  State<CustomCropperScreen> createState() => _CustomCropperScreenState();
}

class _CustomCropperScreenState extends State<CustomCropperScreen> {
  final controller = CropController(
    aspectRatio: 1.0,
    defaultCrop: const Rect.fromLTRB(0.1, 0.1, 0.9, 0.9),
  );

  Uint8List? _imageBytes;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadImageBytes();
  }

  Future<void> _loadImageBytes() async {
    try {
      _imageBytes = await widget.imageFile.readAsBytes();
      setState(() {});
      
    } catch (e) {
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading image: $e'),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<Uint8List?> _captureCircularCroppedImage() async {
    try {
      

      final croppedImage = await controller.croppedBitmap();
      final byteData = await croppedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      final croppedBytes = byteData!.buffer.asUint8List();

      

      // Create circular mask
      final codec = await ui.instantiateImageCodec(croppedBytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      final size = image.width.toDouble();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, size, size));
      final paint = Paint()..isAntiAlias = true;

      // Clip to circle
      canvas.clipPath(
        Path()
          ..addOval(
            Rect.fromCircle(
              center: Offset(size / 2, size / 2),
              radius: size / 2,
            ),
          ),
      );

      canvas.drawImage(image, Offset.zero, paint);

      final picture = recorder.endRecording();
      final circularImage = await picture.toImage(
        size.toInt(),
        size.toInt(),
      );
      final circularByteData = await circularImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      final circularBytes = circularByteData!.buffer.asUint8List();

      
      return circularBytes;
    } catch (e) {
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error cropping image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return null;
    }
  }

  Future<void> _saveCroppedImage() async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      final bytes = await _captureCircularCroppedImage();
      if (bytes != null) {
        // Create a temporary file for the cropped image
        final croppedFile = File('${widget.imageFile.path}.cropped.png');
        await croppedFile.writeAsBytes(bytes);

        

        if (mounted) {
          Navigator.pop(context, croppedFile);
        }
      }
    } catch (e) {
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar
            Container(
              height: 56.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: colors.primary,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8.r,
                    offset: Offset(0, 2.h),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Cancel Button
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      color: colors.surface,
                      size: 24.sp,
                    ),
                    onPressed: _isProcessing
                        ? null
                        : () {
                      
                      Navigator.pop(context);
                    },
                  ),

                  // Title
                  Expanded(
                    child: Center(
                      child: Text(
                        'Crop Profile Picture',
                        style: TextStyle(
                          color: colors.surface,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  // Save Button
                  IconButton(
                    icon: _isProcessing
                        ? SizedBox(
                      width: 24.sp,
                      height: 24.sp,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colors.surface,
                        ),
                      ),
                    )
                        : Icon(
                      Icons.check,
                      color: colors.surface,
                      size: 24.sp,
                    ),
                    onPressed: (_imageBytes == null || _isProcessing)
                        ? null
                        : _saveCroppedImage,
                  ),
                ],
              ),
            ),

            // Crop Area
            Expanded(
              child: _imageBytes == null
                  ? Center(
                child: CircularProgressIndicator(
                  color: colors.primary,
                ),
              )
                  : Padding(
                padding: EdgeInsets.all(16.w),
                child: CropImage(
                  controller: controller,
                  image: Image.memory(_imageBytes!),
                  gridColor: isDarkMode
                      ? Colors.white70
                      : colors.primary.withOpacity(0.5),
                  gridCornerSize: 24.0,
                  minimumImageSize: 50.0,
                  paddingSize: 20.0,
                ),
              ),
            ),

            // Instructions
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: colors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8.r,
                    offset: Offset(0, -2.h),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16.sp,
                    color: colors.textSecondary,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Pinch to zoom, drag to reposition',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}