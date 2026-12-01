import 'package:get/get.dart';
import '../../forming/repository/forming_repository.dart';
import '../controller/profile_controller.dart';
import '../controller/profile_edit_controller.dart';
import '../controller/profile_switch_controller.dart';
import '../repository/profile_repository.dart';
import '../repository/profile_switch_repository.dart';

class ProfileBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileRepository>(() => ProfileRepository());
    Get.lazyPut<ProfileController>(() => ProfileController());
    Get.lazyPut<ProfileSwitchRepository>(() => ProfileSwitchRepository());
    Get.lazyPut<ProfileSwitchController>(() => ProfileSwitchController());
  }
}

class ProfileEditBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileRepository>(() => ProfileRepository());
    Get.lazyPut<FormingRepository>(() => FormingRepository());
    Get.lazyPut<ProfileEditController>(() => ProfileEditController());
  }
}
