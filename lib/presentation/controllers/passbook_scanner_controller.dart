import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/services/ocr_service.dart';
import '../../domain/services/passbook_parser_service.dart';
import '../../data/models/bank_details.dart';

class PassbookScannerController extends GetxController {
  final OcrService _ocrService = OcrService();
  final PassbookParserService _passbookParserService = PassbookParserService();
  final ImagePicker _picker = ImagePicker();

  var isProcessing = false.obs;
  var bankDetails = BankDetails.empty().obs;
  var scannedImage = Rx<File?>(null);
  var errorMessage = ''.obs;

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        await _processImage(File(image.path));
      }
    } catch (e) {
      errorMessage.value = "Failed to pick image: \$e";
    }
  }

  Future<void> _processImage(File image) async {
    isProcessing.value = true;
    errorMessage.value = '';
    scannedImage.value = image;

    try {
      String text = await _ocrService.extractTextFromImage(image);
      if (text.isEmpty) {
        errorMessage.value = "No text found in image.";
      } else {
        bankDetails.value = _passbookParserService.parsePassbook(text);
        if (bankDetails.value.accountNumber.isEmpty && bankDetails.value.ifscCode.isEmpty) {
          errorMessage.value = "Could not detect valid passbook details.";
        }
      }
    } catch (e) {
      errorMessage.value = "Error processing image: \$e";
    } finally {
      isProcessing.value = false;
    }
  }

  void reset() {
    bankDetails.value = BankDetails.empty();
    scannedImage.value = null;
    errorMessage.value = '';
  }
  
  @override
  void onClose() {
    _ocrService.dispose();
    super.onClose();
  }
}
