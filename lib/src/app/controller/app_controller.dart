import 'dart:ui';
import 'package:argiot/src/app/modules/auth/model/get_otp.dart';
import 'package:get/get.dart';

class AppDataController extends GetxController {
  RxString emailId = ''.obs;
  RxString username = ''.obs;
  RxBool isManager = false.obs;

  Rx<GetOtp?> loginState = Rx<GetOtp?>(null);
  Rx<Locale> appLanguage = const Locale('en', 'US').obs;
  RxString apiKey = 'eb0d8580a7a6e8a3a5f25a2d6b1366b8'.obs;

  RxString token = ''.obs;
  ////dev
  // RxString baseUrl = 'https://dev.agriotwifarm.com/api/farmer'.obs;
  // RxString baseUrlWithoutAPi = 'https://dev.agriotwifarm.com'.obs;

  //demo
  RxString baseUrl = 'https://dev.agriotwifarm.com/api/farmer'.obs;
  RxString baseUrlWithoutAPi = 'https://dev.agriotwifarm.com'.obs;

  // //demo
  // RxString baseUrl = 'https://agriotdev.elysiumproduct.com/api/farmer'.obs;
  // RxString baseUrlWithoutAPi = 'https://agriotdev.elysiumproduct.com'.obs;

  // // local
  // RxString baseUrl = 'http://192.168.3.116:8000/api/farmer'.obs;
  // RxString baseUrlWithoutAPi = 'http://192.168.3.116:8000'.obs;

  String weatherBaseUrl = 'https://api.openweathermap.org/data/2.5/weather';
  String weatherApiKey = 'f0dd3d4a11a1446a7e29124d1911268b';
}
