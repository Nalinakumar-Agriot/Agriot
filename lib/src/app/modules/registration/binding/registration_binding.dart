import 'package:get/get.dart';
 
import '../controller/land_picker_controller.dart'; 
 

class LandPickerViewerBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LandPickerController>(() => LandPickerController());
  }
}
