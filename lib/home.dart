import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isProcessing = false;
  File? imageFile;
  Size? imageSize;

  RecognizedText? recognizedText;

  final TextRecognizer textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );
  final ImagePicker imagePicker = ImagePicker();

  Future<void> processImage(ImageSource source) async {
    try {
      final XFile? image = await imagePicker.pickImage(source: source);
      if (image == null) return;

      setState(() {
        isProcessing = true;
        imageFile = File(image.path);
        recognizedText = null;
      });

      final decodedImage = await decodeImageFromList(
        await imageFile!.readAsBytes(),
      );
      imageSize = Size(
        decodedImage.width.toDouble(),
        decodedImage.height.toDouble(),
      );

      final inputImage = InputImage.fromFilePath(image.path);
      final recognizedTextNew = await textRecognizer.processImage(inputImage);

      setState(() {
        recognizedText = recognizedTextNew;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      setState(() => isProcessing = false);
    }
  }

  @override
  void dispose() {
    textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Text Snatcher',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.amber,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.grey.shade900,
              width: double.infinity,
              child:
                  imageFile != null &&
                      imageSize != null &&
                      recognizedText != null
                  ? Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: imageSize!.width,
                          height: imageSize!.height,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(imageFile!, fit: BoxFit.cover),

                              CustomPaint(
                                painter: TextHighlightPainter(
                                  recognizedText!,
                                  imageSize!,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.document_scanner,
                        size: 80,
                        color: Colors.grey,
                      ),
                    ),
            ),
          ),

          Expanded(
            flex: 1,
            child: isProcessing
                ? const Center(child: CircularProgressIndicator())
                : recognizedText == null || recognizedText!.blocks.isEmpty
                ? const Center(
                    child: Text("No text recognized yet. Snap a photo!"),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: recognizedText!.blocks.length,
                    itemBuilder: (context, index) {
                      final block = recognizedText!.blocks[index];

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(block.text),
                          trailing: IconButton(
                            icon: const Icon(Icons.copy, color: Colors.amber),
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: block.text),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Copied to clipboard!'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "gallery",
            backgroundColor: Colors.white,
            onPressed: () => processImage(ImageSource.gallery),
            child: const Icon(Icons.photo_library, color: Colors.amber),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: "camera",
            backgroundColor: Colors.amber,
            onPressed: () => processImage(ImageSource.camera),
            child: const Icon(Icons.camera_alt, color: Colors.black),
          ),
        ],
      ),
    );
  }
}

class TextHighlightPainter extends CustomPainter {
  final RecognizedText recognizedText;
  final Size absoluteImageSize;

  TextHighlightPainter(this.recognizedText, this.absoluteImageSize);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.amber.withOpacity(0.4)
      ..style = PaintingStyle.fill;

    final Paint borderPaint = Paint()
      ..color = Colors.amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final double scaleX = size.width / absoluteImageSize.width;
    final double scaleY = size.height / absoluteImageSize.height;

    for (final TextBlock block in recognizedText.blocks) {
      final rect = block.boundingBox;

      final scaledRect = Rect.fromLTRB(
        rect.left * scaleX,
        rect.top * scaleY,
        rect.right * scaleX,
        rect.bottom * scaleY,
      );

      canvas.drawRect(scaledRect, paint);
      canvas.drawRect(scaledRect, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant TextHighlightPainter oldDelegate) {
    return oldDelegate.recognizedText != recognizedText;
  }
}
