import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../service/utils/pop_messages.dart';
import '../model/my_document_model.dart';
import '../repository/my_documents_repository.dart';

class MyDocumentsController extends GetxController {
  final MyDocumentsRepository repository = Get.find<MyDocumentsRepository>();

  RxList<MyDocument> documents = <MyDocument>[].obs;
  RxList<DocumentCategory> categories = <DocumentCategory>[].obs;
  Rx<DocumentSummary> summary = DocumentSummary().obs;
  RxBool isLoading = false.obs;
  RxBool isUploading = false.obs;

  // Upload form state
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final selectedCategory = ''.obs;
  final selectedFile = Rx<File?>(null);
  final selectedFileName = ''.obs;

  // Edit state
  final isEditMode = false.obs;
  final editingDocId = 0.obs;

  // Delete confirmation

  @override
  void onInit() {
    super.onInit();
    loadDocuments();
    loadCategories();
    loadSummary();
  }

  Future<void> loadDocuments() async {
    isLoading.value = true;
    try {
      documents.value = await repository.getDocuments();
    } catch (e) {
      showError('Failed to load documents: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCategories() async {
    try {
      categories.value = await repository.getCategories();
    } catch (e) {
      showError('Failed to load categories: $e');
    }
  }

  Future<void> loadSummary() async {
    try {
      summary.value = await repository.getSummary();
    } catch (e) {
      // silent
    }
  }

  Future<void> pickFile() async {
    final ImagePicker picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      selectedFile.value = File(file.path);
      selectedFileName.value = file.name;
    }
  }

  Future<void> pickFileFromCamera() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      selectedFile.value = File(photo.path);
      selectedFileName.value = photo.name;
    }
  }

  void clearForm() {
    titleController.clear();
    descriptionController.clear();
    selectedCategory.value = categories.isNotEmpty ? categories.first.name : 'General';
    selectedFile.value = null;
    selectedFileName.value = '';
    isEditMode.value = false;
    editingDocId.value = 0;
  }

  void populateForEdit(MyDocument doc) {
    isEditMode.value = true;
    editingDocId.value = doc.id;
    titleController.text = doc.title;
    descriptionController.text = doc.description ?? '';
    selectedCategory.value = doc.category;
    selectedFile.value = null;
    selectedFileName.value = '';
  }

  Future<void> uploadDocument() async {
    if (titleController.text.trim().isEmpty) {
      showError('Document title is required');
      return;
    }
    if (!isEditMode.value && selectedFile.value == null) {
      showError('Please select a file to upload');
      return;
    }

    isUploading.value = true;
    try {
      if (isEditMode.value) {
        await repository.updateDocument(
          id: editingDocId.value,
          title: titleController.text.trim(),
          category: selectedCategory.value,
          description: descriptionController.text.trim(),
          file: selectedFile.value,
        );
        showSuccess('Document updated successfully!');
      } else {
        await repository.uploadDocument(
          title: titleController.text.trim(),
          category: selectedCategory.value,
          description: descriptionController.text.trim(),
          file: selectedFile.value!,
        );
        showSuccess('Document uploaded successfully!');
      }
      clearForm();
      Get.back();
      await loadDocuments();
      await loadSummary();
    } catch (e) {
      showError('Failed: $e');
    } finally {
      isUploading.value = false;
    }
  }

  void showDeleteDialog(MyDocument doc) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
            SizedBox(width: 8),
            Text('Confirm Delete', style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.orange, size: 48),
            const SizedBox(height: 12),
            const Text('Are you sure you want to delete this document?'),
            const SizedBox(height: 4),
            Text(
              '"${doc.title}" will be permanently removed.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              await _doDelete(doc.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _doDelete(int id) async {
    try {
      await repository.deleteDocument(id);
      showSuccess('Document deleted successfully!');
      await loadDocuments();
      await loadSummary();
    } catch (e) {
      showError('Failed to delete: $e');
    }
  }
}
