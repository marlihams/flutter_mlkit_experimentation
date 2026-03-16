import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_ai/classifier.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:google_mlkit_entity_extraction/google_mlkit_entity_extraction.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class MlScreen extends StatefulWidget {
  const MlScreen({super.key});

  @override
  State<MlScreen> createState() => _MlScreenState();
}

class _MlScreenState extends State<MlScreen> {
  File? _image;
  final picker = ImagePicker();
  String _result = '';
  final TextRecognizer textRecognizer = TextRecognizer();
  final barcodeScanner = BarcodeScanner();
  final classifier = Classifier();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ML Screen')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _image != null
                ? Image.file(_image!, height: 200, width: 200)
                : const SizedBox(height: 200, width: 200),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => _getImage(ImageSource.camera),
                  child: const Text('Take Photo'),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () => _getImage(ImageSource.gallery),
                  child: const Text('Choose from Gallery'),
                ),
              ],
            ),

            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => _image != null
                      ? _recognizeText(_image!)
                      : ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'No image selected. Please select an image first.',
                            ),
                          ),
                        ),
                  child: const Text('Recognize Text'),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () => _image != null
                      ? _scanBarcode(_image!)
                      : ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'No image selected. Please select an image first.',
                            ),
                          ),
                        ),
                  child: const Text('Scan Barcode'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => _result.isNotEmpty
                      ? _detectLanguages(_result)
                      : ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'No text detected. Please select text first.',
                            ),
                          ),
                        ),
                  child: const Text('Detect Languages'),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () => _result.isNotEmpty
                      ? _extractEntityFromText(_result)
                      : ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'No Entity detected. Please select text first.',
                            ),
                          ),
                        ),
                  child: const Text('Extract Entities'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => _image != null
                      ? _getImageLabels(_image!)
                      : ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'No image selected. Please select an image first.',
                            ),
                          ),
                        ),
                  child: const Text('Label Image'),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () => _image != null
                      ? _detectFaces(_image!)
                      : ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'No image selected. Please select an image first.',
                            ),
                          ),
                        ),
                  child: const Text('Detect Faces'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => _result.isNotEmpty
                      ? _classifyText(_result)
                      : ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'No text classified. Please select text first.',
                            ),
                          ),
                        ),
                  child: const Text('Classify Text'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_result.isNotEmpty)
              Text(
                'Recognized Text:\n$_result',
                style: const TextStyle(fontSize: 16),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _classifyText(String text) async {
    try {
      final List<double> result = classifier.classify(text);
      double positive = result[0];
      double negative = result[1];

      setState(() {
        if (positive > negative) {
          _result = 'the sentiment of the text is Positive: $positive';
        } else {
          _result ='the sentiment of the text is Negative: $negative';
        }
      });
    } on Exception catch (e) {
      setState(() {
        _result = 'Error classifying text: $e';
      });
    }
  }

  /// Detect faces from the image
  /// @param image The image file to detect faces from
  Future<void> _detectFaces(File image) async {
    try {
      final faceDetector = FaceDetector(
        options: FaceDetectorOptions(
          enableContours: true,
          enableLandmarks: false,
        ),
      );
      final inputImage = InputImage.fromFile(image);
      final List<Face> faces = await faceDetector.processImage(inputImage);

      setState(() {
        _result =
            'Face detected: ${faces.length} face(s):\n${faces.map((face) => 'Face ID: ${face.trackingId},\n '
                'Bounding Box: ${face.boundingBox}, \n'
                'Left eye open: ${face.leftEyeOpenProbability ?? 'N/A'}, \n'
                'Right eye open: ${face.rightEyeOpenProbability ?? 'N/A'},\n'
                'Smiling Probability: ${face.smilingProbability ?? 'N/A'}').join('\n')}';
      });
      faceDetector.close();
    } on Exception catch (e) {
      print("Error detecting faces: $e");
    }
  }

  /// Get image labels from the image
  /// @param image The image file to label
  Future<void> _getImageLabels(File image) async {
    try {
      final ImageLabeler imageLabeler = ImageLabeler(
        options: ImageLabelerOptions(confidenceThreshold: 0.5),
      );
      final inputImage = InputImage.fromFile(image);
      final List<ImageLabel> labels = await imageLabeler.processImage(
        inputImage,
      );
      setState(() {
        _result = labels
            .map(
              (label) =>
                  'Label: ${label.label} - Confidence: ${label.confidence}',
            )
            .join('\n');
      });
      imageLabeler.close();
    } on Exception catch (e) {
      print("Error labeling image: $e");
    }
  }

  /// Recognize text from the image
  /// @param image The image file to recognize text from
  Future<void> _recognizeText(File image) async {
    final inputImage = InputImage.fromFile(_image!);
    try {
      final RecognizedText recognizedText = await textRecognizer.processImage(
        inputImage,
      );
      setState(() {
        _result = recognizedText.text;
      });
    } on Exception catch (e) {
      setState(() {
        _result = 'Error recognizing text: $e';
      });
    }
  }

  Future<void> _extractEntityFromText(String text) async {
    final entityExtractor = EntityExtractor(
      language: EntityExtractorLanguage.english,
    );
    final annotations = await entityExtractor.annotateText(text);

    setState(() {
      _result = annotations
          .map(
            (annotation) =>
                '''
          Entity text: ${annotation.text} 
          Entity type: ${annotation.entities.fold('', (oldValue, newValue) => '${oldValue}, ${newValue.type.name}')}
          ''',
          )
          .join('\n');
    });
  }

  /// Scan barcode from the image
  /// @param image The image file to scan

  Future<void> _scanBarcode(File image) async {
    final inputImage = InputImage.fromFile(_image!);
    try {
      final List<Barcode> barcodes = await barcodeScanner.processImage(
        inputImage,
      );
      setState(() {
        _result = barcodes
            .map(
              (barcode) =>
                  'Type: ${barcode.type}\nValue: ${barcode.rawValue ?? ''}',
            )
            .join('\n');
      });
    } on Exception catch (e) {
      setState(() {
        _result = 'Error scanning barcode: $e';
      });
    }
  }

  /// Detect languages from the recognized text
  /// @param text The text to detect languages from
  Future<void> _detectLanguages(String text) async {
    // Language detection logic can be implemented here
    final languageIdentifier = LanguageIdentifier(confidenceThreshold: 0.5);
    try {
      final List<IdentifiedLanguage> identifiedLanguages =
          await languageIdentifier.identifyPossibleLanguages(text);
      setState(() {
        _result =
            'Detected languages: ${identifiedLanguages.map((lang) => 'Language: ${lang.languageTag} - Probability: ${lang.confidence * 100}%').join('\n')}\n';
      });
    } on Exception catch (e) {
      setState(() {
        _result = 'Error detecting language: $e';
      });
    }
  }

  /// Get image from camera or gallery
  /// @param source The source of the image (camera or gallery)
  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    try {
      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
        });
      }
    } on Exception catch (e) {
      print('Error picking image: $e');
    }
  }
}
