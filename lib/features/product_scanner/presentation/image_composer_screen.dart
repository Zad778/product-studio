import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:path_provider/path_provider.dart';

class ImageComposerScreen extends StatefulWidget {
  final File productImage;
  final String barcodeValue;
  final String? customText;

  const ImageComposerScreen({
    Key? key,
    required this.productImage,
    required this.barcodeValue,
    this.customText,
  }) : super(key: key);

  @override
  State<ImageComposerScreen> createState() => _ImageComposerScreenState();
}

class _ImageComposerScreenState extends State<ImageComposerScreen> {
  late String _editableText;
  final GlobalKey _globalKey = GlobalKey();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _editableText = widget.customText ?? "";
  }

  Future<void> _editLabels() async {
    TextEditingController controller = TextEditingController(text: _editableText);
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تعديل البيانات المستخرجة'),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'امسح رقم الهاتف أو أضف مقاسات جديدة...',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              setState(() => _editableText = controller.text);
              Navigator.pop(context);
            },
            child: const Text('حفظ التعديل'),
          ),
        ],
      ),
    );
  }

  Color _backgroundColor = Colors.white;
  final List<Color> _swatches = [
    Colors.white, Colors.black, Colors.grey, Colors.red,
    Colors.blue, Colors.green, Colors.yellow, Colors.orange,
    Colors.transparent,
  ];

  Offset _barcodePosition = const Offset(50, 50);
  double _barcodeScale = 1.0;
  double _barcodeRotation = 0.0;
  double _baseBarcodeScale = 1.0;
  double _baseBarcodeRotation = 0.0;

  Offset _productPosition = const Offset(0, 0);
  double _productScale = 1.0;
  double _productRotation = 0.0;
  double _baseProductScale = 1.0;
  double _baseProductRotation = 0.0;

  Future<void> _captureAndSaveImage(bool isShare) async {
    setState(() => _isSaving = true);
    try {
      RenderRepaintBoundary boundary = _globalKey.currentContext!
          .findRenderObject() as RenderRepaintBoundary;
      await Future.delayed(const Duration(milliseconds: 50));
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      final directory = await getTemporaryDirectory();
      final String filePath = '${directory.path}/final_${DateTime.now().millisecondsSinceEpoch}.png';
      final File imgFile = File(filePath);
      await imgFile.writeAsBytes(pngBytes);

      if (isShare) {
        await Share.shareXFiles([XFile(imgFile.path)]);
      } else {
        await Gal.putImage(imgFile.path);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم الحفظ في المعرض'), backgroundColor: Colors.green),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ أثناء الحفظ: $e'), backgroundColor: Colors.red),
        );
      }
    }
    setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('المحرر الذكي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note, size: 30),
            onPressed: _editLabels,
            tooltip: 'تعديل النصوص',
          ),
          if (_isSaving)
            const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2))
          else ...[
            IconButton(icon: const Icon(Icons.share), onPressed: () => _captureAndSaveImage(true)),
            IconButton(icon: const Icon(Icons.save), onPressed: () => _captureAndSaveImage(false)),
          ],
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: RepaintBoundary(
                key: _globalKey,
                child: Container(
                  width: 380,
                  height: 380,
                  decoration: BoxDecoration(
                    color: _backgroundColor,
                    boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 10)],
                  ),
                  child: Stack(
                    children: [
                      // المنتــج
                      Positioned(
                        left: _productPosition.dx,
                        top: _productPosition.dy,
                        child: GestureDetector(
                          onScaleStart: (d) {
                            _baseProductScale = _productScale;
                            _baseProductRotation = _productRotation;
                          },
                          onScaleUpdate: (d) {
                            setState(() {
                              _productScale = (_baseProductScale * d.scale).clamp(0.1, 5.0);
                              _productRotation = _baseProductRotation + d.rotation;
                              _productPosition += d.focalPointDelta;
                            });
                          },
                          child: Transform.rotate(
                            angle: _productRotation,
                            child: Transform.scale(
                              scale: _productScale,
                              child: Image.file(widget.productImage, width: 250, height: 250, fit: BoxFit.contain),
                            ),
                          ),
                        ),
                      ),
                      
                      // الباركـود المطور مع التعديل اليدوي
                      Positioned(
                        left: _barcodePosition.dx,
                        top: _barcodePosition.dy,
                        child: GestureDetector(
                          onScaleStart: (d) {
                            _baseBarcodeScale = _barcodeScale;
                            _baseBarcodeRotation = _barcodeRotation;
                          },
                          onScaleUpdate: (d) {
                            setState(() {
                              _barcodeScale = (_baseBarcodeScale * d.scale).clamp(0.4, 3.0);
                              _barcodeRotation = _baseBarcodeRotation + d.rotation;
                              _barcodePosition += d.focalPointDelta;
                            });
                          },
                          child: Transform.rotate(
                            angle: _barcodeRotation,
                            child: Transform.scale(
                              scale: _barcodeScale,
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4),
                                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      BarcodeWidget(
                                        barcode: Barcode.code128(),
                                        data: widget.barcodeValue,
                                        width: 160,
                                        height: 50,
                                        drawText: false,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        widget.barcodeValue,
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'monospace',
                                        ),
                                      ),
                                      if (_editableText.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 2),
                                          child: Text(
                                            _editableText,
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // شريط الألوان
          Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            color: Colors.black26,
            child: Column(
              children: [
                const Text('لون الخلفية', style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _swatches.length,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    itemBuilder: (context, i) => GestureDetector(
                      onTap: () => setState(() => _backgroundColor = _swatches[i]),
                      child: Container(
                        width: 40,
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        decoration: BoxDecoration(
                          color: _swatches[i],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _backgroundColor == _swatches[i] ? Colors.cyan : Colors.white24,
                            width: 2,
                          ),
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
      floatingActionButton: FloatingActionButton(
        onPressed: _editLabels,
        backgroundColor: Colors.cyan,
        child: const Icon(Icons.edit, color: Colors.black),
        tooltip: 'تعديل النصوص',
      ),
    );
  }
}
