import 'package:get/get.dart';
import '../controller/my_documents_controller.dart';
import '../repository/my_documents_repository.dart';

class MyDocumentsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MyDocumentsRepository>(() => MyDocumentsRepository());
    Get.lazyPut<MyDocumentsController>(() => MyDocumentsController());
  }
}
