import 'package:get/get.dart';
import 'app_routes.dart';
import '../presentation/screens/home_screen.dart';
import '../presentation/screens/card_scanner_screen.dart';
import '../presentation/screens/passbook_scanner_screen.dart';

class AppPages {
  static final routes = [
    GetPage(name: AppRoutes.home, page: () => HomeScreen()),
    GetPage(name: AppRoutes.cardScanner, page: () => CardScannerScreen()),
    GetPage(name: AppRoutes.passbookScanner, page: () => PassbookScannerScreen()),
  ];
}
