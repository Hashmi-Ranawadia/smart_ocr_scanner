import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/card_scanner_controller.dart';

class CardScannerScreen extends StatelessWidget {
  final CardScannerController controller = Get.put(CardScannerController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Scan Card')),
      body: Obx(() {
        if (controller.isProcessing.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text("Analyzing Card Details..."),
              ],
            ),
          );
        }

        if (controller.scannedImage.value != null) {
          return _buildResultView();
        }

        return _buildCameraPreview(context);
      }),
    );
  }

  Widget _buildCameraPreview(BuildContext context) {
    if (!controller.isCameraInitialized.value ||
        controller.cameraController == null) {
      return Center(child: CircularProgressIndicator());
    }

    return Stack(
      children: [
        Positioned.fill(child: CameraPreview(controller.cameraController!)),
        // Overlay for card
        Center(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height:
                MediaQuery.of(context).size.width *
                0.9 *
                0.63, // Standard card ratio
            decoration: BoxDecoration(
              border: Border.all(color: Colors.green, width: 3),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        Positioned(
          bottom: 30,
          left: 0,
          right: 0,
          child: Center(
            child: FloatingActionButton.large(
              onPressed: controller.captureAndProcess,
              child: Icon(Icons.camera_alt),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultView() {
    final details = controller.cardDetails.value;
    final hasError = controller.errorMessage.isNotEmpty;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              controller.scannedImage.value!,
              height: 250,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(height: 24),
          if (hasError)
            Container(
              padding: EdgeInsets.all(16),
              color: Colors.red.shade100,
              child: Text(
                controller.errorMessage.value,
                style: TextStyle(color: Colors.red),
              ),
            )
          else
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Extracted Details",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Divider(),
                    SizedBox(height: 8),
                    _buildDetailRow(
                      "Card Number",
                      details.maskedCardNumber.isNotEmpty
                          ? details.maskedCardNumber
                          : "Not found",
                    ),
                    _buildDetailRow(
                      "Expiry Date",
                      details.expiryDate.isNotEmpty
                          ? details.expiryDate
                          : "Not found",
                    ),
                    _buildDetailRow(
                      "Holder Name",
                      details.holderName.isNotEmpty
                          ? details.holderName
                          : "Not found",
                    ),
                    _buildDetailRow(
                      "Valid (Luhn)",
                      details.isValid ? "Yes" : "No",
                      valueColor: details.isValid ? Colors.green : Colors.red,
                    ),
                  ],
                ),
              ),
            ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: controller.retake,
            child: Text("Scan Again"),
            style: ElevatedButton.styleFrom(padding: EdgeInsets.all(16)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(fontWeight: FontWeight.bold, color: valueColor),
            ),
          ),
        ],
      ),
    );
  }
}
