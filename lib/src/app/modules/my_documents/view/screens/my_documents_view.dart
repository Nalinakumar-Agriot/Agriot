import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../widgets/page_loading.dart';
import '../../controller/my_documents_controller.dart';
import '../../model/my_document_model.dart';
import 'upload_document_view.dart';
import 'document_preview_view.dart';

class MyDocumentsView extends StatelessWidget {
  const MyDocumentsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MyDocumentsController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(titleText: 'My Documents'),
      body: Column(
        children: [
          const SizedBox(height: 6),
          _buildSearchFilter(controller),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await controller.loadDocuments();
                await controller.loadSummary();
              },
              child: _buildDocumentList(controller),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          controller.clearForm();
          Get.to(() => const UploadDocumentView());
        },
        backgroundColor: Colors.green,
        icon: const Icon(Icons.cloud_upload_rounded, color: Colors.white),
        label: const Text(
          'Upload Document',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildSearchFilter(MyDocumentsController controller) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search documents...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 14,
                      ),
                    ),
                    onChanged: (val) {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildDocumentList(MyDocumentsController controller) => Obx(() {
    if (controller.isLoading.value) {
      return const PageLoading();
    }
    if (controller.documents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.folder_off_rounded,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 12),
            Text(
              'No documents uploaded yet.',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap "Upload Document" to get started.',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: controller.documents.length,
      itemBuilder: (context, index) =>
          _buildDocumentCard(controller, controller.documents[index]),
    );
  });

  Widget _buildDocumentCard(MyDocumentsController controller, MyDocument doc) =>
      Dismissible(
        key: Key('doc_${doc.id}'),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.red.shade400,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
        ),
        confirmDismiss: (_) async {
          controller.showDeleteDialog(doc);
          return false;
        },
        child: InkWell(
          onTap: () {
            if (doc.fileUrl != null && doc.fileUrl!.isNotEmpty) {
              Get.to(() => DocumentPreviewView(document: doc));
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: AppStyle.decoration,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _getIconColor(doc.fileType).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _getFileIcon(doc.fileType),
                    color: _getIconColor(doc.fileType),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              doc.category,
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            doc.fileSizeDisplay,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (doc.createdAt != null)
                            Text(
                              DateFormat('MMM dd, yyyy').format(doc.createdAt!),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade400,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: Colors.grey.shade500,
                    size: 20,
                  ),
                  onSelected: (val) {
                    if (val == 'edit') {
                      controller.populateForEdit(doc);
                      Get.to(() => const UploadDocumentView());
                    } else if (val == 'delete') {
                      controller.showDeleteDialog(doc);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_rounded, size: 18),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: Colors.red,
                          ),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

  IconData _getFileIcon(String? fileType) {
    if (fileType == null) return Icons.insert_drive_file_rounded;
    if (fileType.contains('pdf')) return Icons.picture_as_pdf_rounded;
    if (fileType.contains('jpg') ||
        fileType.contains('jpeg') ||
        fileType.contains('png')) {
      return Icons.image_rounded;
    }
    if (fileType.contains('doc') || fileType.contains('docx')) {
      return Icons.description_rounded;
    }
    if (fileType.contains('xls') || fileType.contains('xlsx')) {
      return Icons.table_chart_rounded;
    }
    return Icons.insert_drive_file_rounded;
  }

  Color _getIconColor(String? fileType) {
    if (fileType == null) return Colors.grey;
    if (fileType.contains('pdf')) return Colors.red;
    if (fileType.contains('jpg') ||
        fileType.contains('jpeg') ||
        fileType.contains('png')) {
      return Colors.blue;
    }
    if (fileType.contains('doc') || fileType.contains('docx')) {
      return Colors.blue.shade700;
    }
    if (fileType.contains('xls') || fileType.contains('xlsx')) {
      return Colors.green;
    }
    return Colors.grey;
  }
}
