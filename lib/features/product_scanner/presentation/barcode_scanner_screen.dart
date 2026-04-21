import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:path_provider/path_provider.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'image_composer_screen.dart';

class BarcodeScannerScreen extends StatefulWidget {
  final File productImage;
  
  const BarcodeScannerScreen({Key? key, required this.productImage}) : super(key: key);

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(returnImage: true);
  final TextRecognizer _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  
  bool _isProcessing = false;

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final String? rawValue = barcodes.first.rawValue;
      if (rawValue != null) {
        setState(() => _isProcessing = true);
        await _controller.stop();
        
        String? extractedText;
        
        try {
          final Uint8List? imageBytes = capture.image;
          if (imageBytes != null) {
            final directory = await getTemporaryDirectory();
            final filePath = '${directory.path}/ocr_frame_${DateTime.now().millisecondsSinceEpoch}.jpg';
            final file = File(filePath);
            await file.writeAsBytes(imageBytes);
            
            final inputImage = InputImage.fromFilePath(filePath);
            final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
            
            // حساب منطقة الباركود يدوياً من الزوايا (Corners) لأن الإصدار الحالي لا يحتوي على boundingBox
            Rect? barcodeRect;
            final List<Offset>? corners = barcodes.first.corners;
            
            if (corners != null && corners.isNotEmpty) {
              double left = corners.first.dx;
              double top = corners.first.dy;
              double right = corners.first.dx;
              double bottom = corners.first.dy;

              for (final corner in corners) {
                if (corner.dx < left) left = corner.dx;
                if (corner.dx > right) right = corner.dx;
                if (corner.dy < top) top = corner.dy;
                if (corner.dy > bottom) bottom = corner.dy;
              }
              barcodeRect = Rect.fromLTRB(left, top, right, bottom);
            }
            
            if (barcodeRect != null) {
              List<Map<String, dynamic>> candidates = [];

              for (var block in recognizedText.blocks) {
                final b = block.boundingBox;
                double verticalDistance = barcodeRect.top - b.bottom;
                
                // البحث فوق الباركود بمرونة
                bool isAbove = b.bottom < (barcodeRect.top + 25);
                bool isNotTooFar = verticalDistance < (barcodeRect.height * 5);

                if (isAbove && isNotTooFar) {
                  candidates.add({
                    'text': block.text,
                    'top': b.top,
                  });
                }
              }

              if (candidates.isNotEmpty) {
                candidates.sort((a, b) => a['top'].compareTo(b['top']));
                
                List<String> measurementLines = [];
                
                // الأنماط الشائعة للمقاسات والموديلات
                // 1. أرقام الموديلات (مثلاً NO: BK25 أو 09-123)
                final modelRegex = RegExp(r'(NO[:\s]|REF[:\s]|ITEM[:\s]|\d{2,}-\d+)');
                // 2. المقاسات والكميات (مثلاً 1 PCS أو 100ml أو 50mm)
                final sizeRegex = RegExp(r'(\d+\s*(PCS|PC|MM|CM|ML|GR|KG|INCH|Size))', caseSensitive: false);
                // 3. الأبعاد (مثلاً 10x20 أو 10*20)
                final dimensionRegex = RegExp(r'(\d+\s*[xX\*]\s*\d+)');

                for (var candidate in candidates) {
                  String text = candidate['text'] as String;
                  String cleanText = text.trim();

                  // إذا كان النص يطابق أي من أنماط المقاسات أو الموديلات، نقوم بإضافته
                  if (modelRegex.hasMatch(cleanText) || 
                      sizeRegex.hasMatch(cleanText) || 
                      dimensionRegex.hasMatch(cleanText) ||
                      // استثناء للكلمات القصيرة جداً التي غالباً ما تكون رموز مقاسات (مثل XL, S, M, L)
                      (cleanText.length <= 3 && RegExp(r'^[a-zA-Z\d]+$').hasMatch(cleanText))) {
                    
                    measurementLines.add(cleanText);
                  }
                }
                
                // إذا لم يجد أي نمط، نأخذ آخر سطر فوق الباركود لأنه غالباً ما يكون رقم الموديل
                if (measurementLines.isEmpty && candidates.isNotEmpty) {
                   measurementLines.add(candidates.last['text']);
                }

                extractedText = measurementLines.join('\n');
              }
            }

            // إذا لم يتم العثور على نص مكاني، نأخذ أول نصوص واضحة
            if (extractedText == null || extractedText.isEmpty) {
              if (recognizedText.blocks.isNotEmpty) {
                extractedText = recognizedText.blocks
                    .where((b) => b.text.length > 3)
                    .take(2)
                    .map((e) => e.text)
                    .join('\n');
              }
            }
          }
        } catch (e) {
          debugPrint('OCR Error: $e');
        }

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => ImageComposerScreen(
                productImage: widget.productImage,
                barcodeValue: rawValue,
                customText: extractedText?.trim(),
              ),
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ماسح البيانات الذكي')),
      body: Stack(
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          Center(
            child: Container(
              width: 280,
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('ضع الباركود والنص هنا', 
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                ),
              ),
            ),
          ),
          if (_isProcessing)
            Container(
              color: Colors.black87,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.cyan),
                    SizedBox(height: 20),
                    Text('جاري استخراج البيانات بدقة...', 
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
