import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:google_mlkit_subject_segmentation/google_mlkit_subject_segmentation.dart';
import 'barcode_scanner_screen.dart';

class ProductCaptureScreen extends StatefulWidget {
  const ProductCaptureScreen({Key? key}) : super(key: key);

  @override
  State<ProductCaptureScreen> createState() => _ProductCaptureScreenState();
}

class _ProductCaptureScreenState extends State<ProductCaptureScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _imageFile;
  bool _isProcessing = false;
  late final SubjectSegmenter _segmenter;

  @override
  void initState() {
    super.initState();
    final options = SubjectSegmenterOptions(
      enableForegroundConfidenceMask: false,
      enableForegroundBitmap: true,
      enableMultipleSubjects: SubjectResultOptions(
        enableConfidenceMask: false,
        enableSubjectBitmap: false,
      ),
    );
    _segmenter = SubjectSegmenter(options: options);
  }

  @override
  void dispose() {
    _segmenter.close();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
        _processBackgroundRemoval();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في التقاط الصورة: $e')),
      );
    }
  }

  Future<void> _processBackgroundRemoval() async {
    if (_imageFile == null) return;
    
    setState(() {
      _isProcessing = true;
    });

    try {
      final inputImage = InputImage.fromFile(_imageFile!);
      final SubjectSegmentationResult result = await _segmenter.processImage(inputImage);

      if (result.foregroundBitmap != null) {
        // We received the transparent foreground image directly from ML Kit!
        final directory = await getTemporaryDirectory();
        final path = '${directory.path}/ml_processed_${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File(path);
        await file.writeAsBytes(result.foregroundBitmap!);
        
        setState(() {
          _imageFile = file;
        });
      }
    } catch (e) {
      debugPrint('ML Background removal error: $e');
    }

    setState(() {
      _isProcessing = false;
    });

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BarcodeScannerScreen(
            productImage: _imageFile!,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تصوير المنتج'),
      ),
      body: Center(
        child: _isProcessing
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('جاري إزالة الخلفية بالذكاء الاصطناعي بدقة عالية...'),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inventory_2_outlined, size: 100, color: Colors.grey),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: 250,
                    child: ElevatedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('التقاط بالكاميرا'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 250,
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('اختيار من المعرض'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: Theme.of(context).primaryColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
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
