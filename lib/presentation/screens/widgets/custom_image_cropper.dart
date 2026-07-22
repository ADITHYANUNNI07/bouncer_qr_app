// import 'dart:io';
// import 'dart:ui' as ui;
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:bouncer_qr_app/res/res.dart';

// class CustomImageCropper extends StatefulWidget {
//   final String imagePath;
//   final Function(String) onCropComplete;
//   final VoidCallback onCancel;

//   const CustomImageCropper({
//     super.key,
//     required this.imagePath,
//     required this.onCropComplete,
//     required this.onCancel,
//   });

//   @override
//   State<CustomImageCropper> createState() => _CustomImageCropperState();
// }

// class _CustomImageCropperState extends State<CustomImageCropper>
//     with TickerProviderStateMixin {
//   late ui.Image _image;
//   bool _isImageLoaded = false;
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;

//   // Crop area
//   Rect _cropRect = Rect.zero;
//   double _scale = 1.0;
//   Offset _offset = Offset.zero;

//   // History for undo/redo
//   List<Map<String, dynamic>> _history = [];
//   int _historyIndex = -1;

//   // UI state
//   bool _isLoading = false;
//   bool _showTooltip = true;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
//     );
//     _loadImage();

//     // Auto-hide tooltip after 3 seconds
//     Future.delayed(const Duration(seconds: 3), () {
//       if (mounted && _showTooltip) {
//         setState(() {
//           _showTooltip = false;
//         });
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadImage() async {
//     try {
//       final file = File(widget.imagePath);
//       final bytes = await file.readAsBytes();
//       final codec = await ui.instantiateImageCodec(bytes);
//       final frame = await codec.getNextFrame();
//       _image = frame.image;

//       setState(() {
//         _isImageLoaded = true;
//         _initializeCropRect();
//       });

//       _animationController.forward();

//       // Set initial scale to fit image properly
//       final size = MediaQuery.of(context).size;
//       final imageAspectRatio = _image.width / _image.height;
//       final screenAspectRatio = size.width / size.height;

//       if (imageAspectRatio > screenAspectRatio) {
//         // Image is wider - scale to fit width
//         _scale = size.width / _image.width;
//       } else {
//         // Image is taller - scale to fit height
//         _scale = size.height / _image.height;
//       }

//       // Ensure scale is reasonable
//       _scale = _scale.clamp(0.3, 2.0);
//     } catch (e) {
//       debugPrint('Error loading image: $e');
//     }
//   }

//   void _initializeCropRect() {
//     final size = MediaQuery.of(context).size;
//     final imageAspectRatio = _image.width / _image.height;
//     final screenAspectRatio = size.width / size.height;

//     double cropSize;

//     // Show image in original size initially
//     if (imageAspectRatio > screenAspectRatio) {
//       // Image is wider than screen
//       cropSize = size.width * 0.8; // Increased from 0.5 to 0.7
//     } else {
//       // Image is taller than screen
//       cropSize = size.height * 0.7; // Increased from 0.4 to 0.6
//     }

//     _cropRect = Rect.fromCenter(
//       center: Offset(size.width / 2, size.height / 2),
//       width: cropSize,
//       height: cropSize, // Always square for circle
//     );

//     // Save initial state
//     _saveState();
//   }

//   @override
//   Widget build(BuildContext context) => Scaffold(
//     backgroundColor: Colors.black,
//     body: SafeArea(
//       child: Stack(
//         children: [
//           Container(
//             color: Colors.black,
//             height: MediaQuery.of(context).size.height,
//             width: MediaQuery.of(context).size.width,
//           ),
//           Column(
//             children: [
//               // Header

//               // Image cropper area
//               Expanded(
//                 child: _isImageLoaded
//                     ? _buildImageCropper()
//                     : _buildLoadingIndicator(),
//               ),

//               // Bottom controls
//               //_buildBottomControls(),
//             ],
//           ),
//           Positioned(top: 0, left: 0, right: 0, child: _buildHeader()),
//         ],
//       ),
//     ),
//   );

//   Widget _buildHeader() {
//     return Container(
//       padding: Dimens.edgeInsetsAll(Dimens.sixteen),
//       child: Row(
//         children: [
//           GestureDetector(
//             onTap: () {
//               widget.onCancel();
//               Navigator.of(context).pop();
//             },
//             child: Container(
//               padding: Dimens.edgeInsetsAll(Dimens.eight),
//               decoration: BoxDecoration(
//                 color: AppColors.color202020,
//                 borderRadius: BorderRadius.circular(Dimens.eight),
//               ),
//               child: Icon(
//                 Icons.close_rounded,
//                 color: AppColors.whiteColor,
//                 size: Dimens.twenty,
//               ),
//             ),
//           ),
//           Spacer(),
//           Text(
//             'Crop Image',
//             style: Styles.white16w600.copyWith(
//               fontSize: Dimens.eighteen,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//           ),
//           Spacer(),
//           Row(
//             children: [
//               // Undo button
//               if (_historyIndex > 0)
//                 GestureDetector(
//                   onTap: _undo,
//                   child: Container(
//                     padding: Dimens.edgeInsetsAll(Dimens.eight),
//                     decoration: BoxDecoration(
//                       color: AppColors.color202020,
//                       borderRadius: BorderRadius.circular(Dimens.eight),
//                     ),
//                     child: Icon(
//                       Icons.undo_rounded,
//                       color: AppColors.whiteColor,
//                       size: Dimens.twenty,
//                     ),
//                   ),
//                 ),
//               if (_historyIndex > 0) Dimens.boxWidth8,
//               // Redo button
//               if (_historyIndex < _history.length - 1)
//                 GestureDetector(
//                   onTap: _redo,
//                   child: Container(
//                     padding: Dimens.edgeInsetsAll(Dimens.eight),
//                     decoration: BoxDecoration(
//                       color: AppColors.color202020,
//                       borderRadius: BorderRadius.circular(Dimens.eight),
//                     ),
//                     child: Icon(
//                       Icons.redo_rounded,
//                       color: AppColors.whiteColor,
//                       size: Dimens.twenty,
//                     ),
//                   ),
//                 ),
//               if (_historyIndex < _history.length - 1) Dimens.boxWidth8,
//               // Reset button
//               GestureDetector(
//                 onTap: _resetCropArea,
//                 child: Container(
//                   padding: Dimens.edgeInsetsAll(Dimens.eight),
//                   decoration: BoxDecoration(
//                     color: AppColors.color202020,
//                     borderRadius: BorderRadius.circular(Dimens.eight),
//                   ),
//                   child: Icon(
//                     Icons.refresh_rounded,
//                     color: AppColors.whiteColor,
//                     size: Dimens.twenty,
//                   ),
//                 ),
//               ),
//               Dimens.boxWidth8,
//               // Crop button
//               GestureDetector(
//                 onTap: _isLoading ? null : _cropImage,
//                 child: Container(
//                   padding: Dimens.edgeInsetsAll(Dimens.eight),
//                   decoration: BoxDecoration(
//                     color: _isLoading
//                         ? AppColors.color808080
//                         : AppColors.primaryColor,
//                     borderRadius: BorderRadius.circular(Dimens.eight),
//                   ),
//                   child: _isLoading
//                       ? SizedBox(
//                           width: Dimens.twenty,
//                           height: Dimens.twenty,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor: AlwaysStoppedAnimation<Color>(
//                               AppColors.whiteColor,
//                             ),
//                           ),
//                         )
//                       : Icon(
//                           Icons.check_rounded,
//                           color: AppColors.blackColor,
//                           size: Dimens.twenty,
//                         ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildImageCropper() {
//     return FadeTransition(
//       opacity: _fadeAnimation,
//       child: GestureDetector(
//         onScaleStart: _onScaleStart,
//         onScaleUpdate: _onScaleUpdate,

//         child: Stack(
//           children: [
//             CustomPaint(
//               painter: ImageCropperPainter(
//                 image: _image,
//                 cropRect: _cropRect,
//                 scale: _scale,
//                 offset: _offset,
//               ),
//               size: Size.infinite,
//             ),
//             // Help tooltip
//             if (_showTooltip)
//               Positioned(
//                 top: 20,
//                 left: 20,
//                 child: Container(
//                   padding: Dimens.edgeInsetsAll(Dimens.eight),
//                   decoration: BoxDecoration(
//                     color: Colors.black.withValues(alpha: 0.7),
//                     borderRadius: BorderRadius.circular(Dimens.eight),
//                   ),
//                   child: Text(
//                     'Pinch to zoom • Drag to move',
//                     style: Styles.white14w400.copyWith(fontSize: Dimens.ten),
//                   ),
//                 ),
//               ),
//             // Show above button when image is large
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildLoadingIndicator() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           CircularProgressIndicator(
//             valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
//           ),
//           Dimens.boxHeight16,
//           Text('Loading image...', style: Styles.white14w400),
//         ],
//       ),
//     );
//   }

//   void _onScaleStart(ScaleStartDetails details) {
//     // Hide tooltip when user starts interacting
//     if (_showTooltip) {
//       setState(() {
//         _showTooltip = false;
//       });
//     }
//   }

//   void _onScaleUpdate(ScaleUpdateDetails details) {
//     setState(() {
//       if (details.scale != 1.0) {
//         // User is scaling the image - reduce sensitivity
//         _scale = (_scale * details.scale).clamp(0.3, 2.0); // Reduced range
//       } else {
//         // User is panning
//         _offset += details.focalPointDelta;
//       }
//       _updateCropRectPosition();
//     });

//     // Save state after significant changes (debounced)
//     if (details.scale != 1.0 || details.focalPointDelta.distance > 5) {
//       _saveState();
//     }
//   }

//   void _updateCropRectPosition() {
//     // Allow more freedom for movement - only keep crop area within screen bounds
//     final size = MediaQuery.of(context).size;
//     final cropRadius = _cropRect.width / 2;

//     // Calculate new center position
//     double newCenterX = _cropRect.center.dx + _offset.dx;
//     double newCenterY = _cropRect.center.dy + _offset.dy;

//     // Keep crop area within screen bounds with some padding
//     newCenterX = newCenterX.clamp(cropRadius, size.width - cropRadius);
//     newCenterY = newCenterY.clamp(cropRadius, size.height - cropRadius);

//     // Update crop rect position
//     _cropRect = Rect.fromCenter(
//       center: Offset(newCenterX, newCenterY),
//       width: _cropRect.width,
//       height: _cropRect.height,
//     );

//     // Reset offset since we've applied it
//     _offset = Offset.zero;
//   }

//   Future<void> _cropImage() async {
//     if (_isLoading) return;

//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       final croppedPath = await _performCrop();
//       if (croppedPath != null) {
//         HapticFeedback.heavyImpact();
//         widget.onCropComplete(croppedPath);
//         Navigator.of(context).pop();
//       }
//     } catch (e) {
//       debugPrint('Error cropping image: $e');
//       HapticFeedback.vibrate();
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Failed to crop image. Please try again.'),
//             backgroundColor: AppColors.redColor,
//           ),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   Future<String?> _performCrop() async {
//     try {
//       // Create a picture recorder with crop rect size
//       final recorder = ui.PictureRecorder();
//       final canvas = Canvas(recorder);

//       // Calculate the scaled and offset image
//       final imageSize = Size(_image.width.toDouble(), _image.height.toDouble());
//       final screenSize = MediaQuery.of(context).size;

//       // Calculate the image rect that fits the screen
//       final imageRect = Rect.fromCenter(
//         center: Offset(screenSize.width / 2, screenSize.height / 2),
//         width: imageSize.width * _scale,
//         height: imageSize.height * _scale,
//       );

//       // Apply offset
//       final offsetImageRect = imageRect.translate(_offset.dx, _offset.dy);

//       // Calculate the crop area relative to the image
//       final cropCenter = _cropRect.center;
//       final cropRadius = _cropRect.width / 2;

//       // Create a circular clip path
//       final clipPath = Path()
//         ..addOval(
//           Rect.fromCircle(
//             center: Offset(cropRadius, cropRadius),
//             radius: cropRadius,
//           ),
//         );

//       // Apply the clip path
//       canvas.clipPath(clipPath);

//       // Calculate the crop area in image coordinates
//       final cropCenterInImage = Offset(
//         (cropCenter.dx - offsetImageRect.left) / _scale,
//         (cropCenter.dy - offsetImageRect.top) / _scale,
//       );
//       final cropRadiusInImage = cropRadius / _scale;

//       // Calculate the source rect (what part of the image to draw)
//       final sourceRect = Rect.fromLTWH(
//         cropCenterInImage.dx - cropRadiusInImage,
//         cropCenterInImage.dy - cropRadiusInImage,
//         cropRadiusInImage * 2,
//         cropRadiusInImage * 2,
//       );

//       // Ensure the source rect is within image bounds
//       final clampedSourceRect = Rect.fromLTWH(
//         sourceRect.left.clamp(0.0, _image.width.toDouble()),
//         sourceRect.top.clamp(0.0, _image.height.toDouble()),
//         sourceRect.width.clamp(0.0, _image.width.toDouble() - sourceRect.left),
//         sourceRect.height.clamp(0.0, _image.height.toDouble() - sourceRect.top),
//       );

//       // Calculate the destination rect (where to draw it)
//       final destRect = Rect.fromLTWH(0, 0, _cropRect.width, _cropRect.height);

//       // Draw the image
//       canvas.drawImageRect(_image, clampedSourceRect, destRect, Paint());

//       // Convert to picture
//       final picture = recorder.endRecording();
//       final image = await picture.toImage(
//         _cropRect.width.toInt(),
//         _cropRect.height.toInt(),
//       );

//       // Convert to bytes
//       final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
//       final bytes = byteData!.buffer.asUint8List();

//       // Save to temporary file
//       final tempDir = await getTemporaryDirectory();
//       final fileName = 'cropped_${DateTime.now().millisecondsSinceEpoch}.png';
//       final file = File('${tempDir.path}/$fileName');
//       await file.writeAsBytes(bytes);

//       return file.path;
//     } catch (e) {
//       debugPrint('Error in _performCrop: $e');
//       return null;
//     }
//   }

//   void _resetCropArea() {
//     setState(() {
//       // Reset to original scale
//       final size = MediaQuery.of(context).size;
//       final imageAspectRatio = _image.width / _image.height;
//       final screenAspectRatio = size.width / size.height;

//       if (imageAspectRatio > screenAspectRatio) {
//         _scale = size.width / _image.width;
//       } else {
//         _scale = size.height / _image.height;
//       }
//       _scale = _scale.clamp(0.3, 2.0);

//       _offset = Offset.zero;
//       _cropRect = Rect.fromCenter(
//         center: MediaQuery.of(context).size.center(Offset.zero),
//         width: size.width * 0.8,
//         height: size.width * 0.8,
//       );
//     });

//     // Save state after reset
//     _saveState();
//     HapticFeedback.mediumImpact();
//   }

//   void _saveState() {
//     // Remove any states after current index
//     if (_historyIndex < _history.length - 1) {
//       _history = _history.sublist(0, _historyIndex + 1);
//     }

//     // Add current state
//     _history.add({'cropRect': _cropRect, 'scale': _scale, 'offset': _offset});

//     // Keep only last 10 states
//     if (_history.length > 10) {
//       _history.removeAt(0);
//     }

//     _historyIndex = _history.length - 1;
//   }

//   void _loadState(Map<String, dynamic> state) {
//     _cropRect = state['cropRect'];
//     _scale = state['scale'];
//     _offset = state['offset'];
//   }

//   void _undo() {
//     if (_historyIndex > 0) {
//       _historyIndex--;
//       final state = _history[_historyIndex];
//       _loadState(state);
//       setState(() {});
//       HapticFeedback.lightImpact();
//     }
//   }

//   void _redo() {
//     if (_historyIndex < _history.length - 1) {
//       _historyIndex++;
//       final state = _history[_historyIndex];
//       _loadState(state);
//       setState(() {});
//       HapticFeedback.lightImpact();
//     }
//   }
// }

// class ImageCropperPainter extends CustomPainter {
//   final ui.Image image;
//   final Rect cropRect;
//   final double scale;
//   final Offset offset;

//   ImageCropperPainter({
//     required this.image,
//     required this.cropRect,
//     required this.scale,
//     required this.offset,
//   });

//   @override
//   void paint(Canvas canvas, Size size) {
//     // Draw the image
//     final imageSize = Size(image.width.toDouble(), image.height.toDouble());
//     final imageRect = Rect.fromCenter(
//       center: Offset(size.width / 2, size.height / 2),
//       width: imageSize.width * scale,
//       height: imageSize.height * scale,
//     );

//     final offsetImageRect = imageRect.translate(offset.dx, offset.dy);

//     canvas.drawImageRect(
//       image,
//       Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
//       offsetImageRect,
//       Paint(),
//     );

//     // Draw overlay
//     final overlayPaint = Paint()
//       ..color = Colors.black.withValues(alpha: 0.5)
//       ..style = PaintingStyle.fill;

//     // Draw the dark overlay around the crop area
//     final path = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
//     path.addRRect(
//       RRect.fromRectAndRadius(cropRect, Radius.circular(cropRect.width / 2)),
//     );
//     path.fillType = PathFillType.evenOdd;

//     canvas.drawPath(path, overlayPaint);

//     // Draw subtle shadow around crop area
//     final shadowPaint = Paint()
//       ..color = Colors.black.withValues(alpha: 0.3)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 8
//       ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4);

//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         cropRect.inflate(4),
//         Radius.circular(cropRect.width / 2),
//       ),
//       shadowPaint,
//     );

//     // Draw outer border (white)
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         cropRect.inflate(1),
//         Radius.circular(cropRect.width / 2),
//       ),
//       Paint()
//         ..color = Colors.white
//         ..style = PaintingStyle.stroke
//         ..strokeWidth = 4,
//     );

//     // Draw glow effect
//     final glowPaint = Paint()
//       ..color = AppColors.primaryColor.withValues(alpha: 0.3)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 6
//       ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2);

//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         cropRect.inflate(2),
//         Radius.circular(cropRect.width / 2),
//       ),
//       glowPaint,
//     );

//     // Draw inner border (primary color)
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(cropRect, Radius.circular(cropRect.width / 2)),
//       Paint()
//         ..color = AppColors.primaryColor
//         ..style = PaintingStyle.stroke
//         ..strokeWidth = 2,
//     );

//     // Draw guide lines extending from corners
//     final guidePaint = Paint()
//       ..color = Colors.white.withValues(alpha: 0.2)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 1;

//     // Extend lines from corners
//     final extensionLength = 20.0;

//     // Top-left corner
//     canvas.drawLine(
//       Offset(cropRect.left, cropRect.top),
//       Offset(cropRect.left - extensionLength, cropRect.top),
//       guidePaint,
//     );
//     canvas.drawLine(
//       Offset(cropRect.left, cropRect.top),
//       Offset(cropRect.left, cropRect.top - extensionLength),
//       guidePaint,
//     );

//     // Top-right corner
//     canvas.drawLine(
//       Offset(cropRect.right, cropRect.top),
//       Offset(cropRect.right + extensionLength, cropRect.top),
//       guidePaint,
//     );
//     canvas.drawLine(
//       Offset(cropRect.right, cropRect.top),
//       Offset(cropRect.right, cropRect.top - extensionLength),
//       guidePaint,
//     );

//     // Bottom-left corner
//     canvas.drawLine(
//       Offset(cropRect.left, cropRect.bottom),
//       Offset(cropRect.left - extensionLength, cropRect.bottom),
//       guidePaint,
//     );
//     canvas.drawLine(
//       Offset(cropRect.left, cropRect.bottom),
//       Offset(cropRect.left, cropRect.bottom + extensionLength),
//       guidePaint,
//     );

//     // Bottom-right corner
//     canvas.drawLine(
//       Offset(cropRect.right, cropRect.bottom),
//       Offset(cropRect.right + extensionLength, cropRect.bottom),
//       guidePaint,
//     );
//     canvas.drawLine(
//       Offset(cropRect.right, cropRect.bottom),
//       Offset(cropRect.right, cropRect.bottom + extensionLength),
//       guidePaint,
//     );
//     // Draw center indicator
//     final center = cropRect.center;
//     final centerPaint = Paint()
//       ..color = Colors.white
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 1;

//     // Draw crosshair
//     final crosshairSize = 20.0;
//     canvas.drawLine(
//       Offset(center.dx - crosshairSize, center.dy),
//       Offset(center.dx + crosshairSize, center.dy),
//       centerPaint,
//     );
//     canvas.drawLine(
//       Offset(center.dx, center.dy - crosshairSize),
//       Offset(center.dx, center.dy + crosshairSize),
//       centerPaint,
//     );

//     // Draw center circle
//     canvas.drawCircle(
//       center,
//       3,
//       Paint()
//         ..color = Colors.white
//         ..style = PaintingStyle.fill,
//     );
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) {
//     if (oldDelegate is ImageCropperPainter) {
//       return oldDelegate.image != image ||
//           oldDelegate.cropRect != cropRect ||
//           oldDelegate.scale != scale ||
//           oldDelegate.offset != offset;
//     }
//     return true;
//   }
// }
