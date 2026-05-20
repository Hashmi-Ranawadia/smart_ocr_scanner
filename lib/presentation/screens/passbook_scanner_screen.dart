import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/passbook_scanner_controller.dart';

class PassbookScannerScreen extends StatelessWidget {
  final PassbookScannerController controller = Get.put(
    PassbookScannerController(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Scan Passbook')),
      body: Obx(() {
        if (controller.isProcessing.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text("Analyzing Passbook Details..."),
              ],
            ),
          );
        }

        if (controller.scannedImage.value != null) {
          return _buildResultView();
        }

        return _buildSelectionView();
      }),
    );
  }

  Widget _buildSelectionView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book, size: 80, color: Colors.grey),
          SizedBox(height: 24),
          Text("Select image source", style: TextStyle(fontSize: 18)),
          SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => controller.pickImage(ImageSource.camera),
                icon: Icon(Icons.camera_alt),
                label: Text("Camera"),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
              ),
              SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () => controller.pickImage(ImageSource.gallery),
                icon: Icon(Icons.photo_library),
                label: Text("Gallery"),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultView() {
    final details = controller.bankDetails.value;
    final hasError = controller.errorMessage.isNotEmpty;

    print("IFSC: ${details.ifscCode}");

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
                      "Account Number",
                      details.accountNumber.isNotEmpty
                          ? details.accountNumber
                          : "Not found",
                    ),
                    _buildDetailRow(
                      "IFSC Code",
                      details.ifscCode.isNotEmpty
                          ? details.ifscCode
                          : "Not found",
                    ),
                    _buildDetailRow(
                      "Holder Name",
                      details.accountHolderName.isNotEmpty
                          ? details.accountHolderName
                          : "Not found",
                    ),
                  ],
                ),
              ),
            ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: controller.reset,
            child: Text("Scan Another"),
            style: ElevatedButton.styleFrom(padding: EdgeInsets.all(16)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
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
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
