import 'dart:io';
import 'package:camera/camera.dart';
import 'package:get/get.dart';
import '../../domain/services/ocr_service.dart';
import '../../domain/services/card_parser_service.dart';
import '../../data/models/card_details.dart';

class CardScannerController extends GetxController {
  final OcrService _ocrService = OcrService();
  final CardParserService _cardParserService = CardParserService();

  CameraController? cameraController;
  List<CameraDescription>? cameras;
  
  var isCameraInitialized = false.obs;
  var isProcessing = false.obs;
  var cardDetails = CardDetails.empty().obs;
  var scannedImage = Rx<File?>(null);
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      cameras = await availableCameras();
      if (cameras != null && cameras!.isNotEmpty) {
        cameraController = CameraController(cameras![0], ResolutionPreset.high, enableAudio: false);
        await cameraController!.initialize();
        isCameraInitialized.value = true;
      } else {
        errorMessage.value = "No camera found";
      }
    } catch (e) {
      errorMessage.value = "Error initializing camera: \$e";
    }
  }

  Future<void> captureAndProcess() async {
    if (cameraController == null || !cameraController!.value.isInitialized) return;
    
    try {
      isProcessing.value = true;
      errorMessage.value = '';
      
      final XFile image = await cameraController!.takePicture();
      scannedImage.value = File(image.path);
      
      String text = await _ocrService.extractTextFromImage(scannedImage.value!);
      if (text.isEmpty) {
        errorMessage.value = "No text found in image. Please try again with a clearer image.";
      } else {
        cardDetails.value = _cardParserService.parseCard(text);
        if (!cardDetails.value.isValid && cardDetails.value.cardNumber.isEmpty) {
          errorMessage.value = "Could not detect a valid card. Please ensure the card is clear.";
        }
      }
    } catch (e) {
      errorMessage.value = "Error processing image: \$e";
    } finally {
      isProcessing.value = false;
    }
  }

  void retake() {
    cardDetails.value = CardDetails.empty();
    scannedImage.value = null;
    errorMessage.value = '';
    // Re-initialize camera if needed, or just let the widget rebuild.
    // The camera is still initialized and running unless disposed.
  }

  @override
  void onClose() {
    cameraController?.dispose();
    _ocrService.dispose();
    super.onClose();
  }
}
