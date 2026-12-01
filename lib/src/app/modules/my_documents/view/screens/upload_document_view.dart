import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../controller/my_documents_controller.dart';

class UploadDocumentView extends GetView<MyDocumentsController> {
  const UploadDocumentView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: Obx(
        () => CustomAppBar(
          titleText: controller.isEditMode.value
              ? 'Edit Document'
              : 'Upload Document',
          showBackButton: true,
        ),
      ),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionCard(
            icon: Icons.description_rounded,
            iconColor: AppColors.primary,
            title: 'Document Details',
            subtitle: 'Title of the document',
            children: [
              // Document Title
              _buildLabel('Document Title *'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: controller.titleController,
                hint: 'e.g. Land Deed / Fertilizer Receipt',
              ),
            ],
          ),
          const SizedBox(height: 8),

          // // Category
          // _buildLabel('Category'),
          // const SizedBox(height: 6),
          // _buildCategoryDropdown(controller),
          // const SizedBox(height: 16),
          _buildSectionCard(
            icon: Icons.cloud_upload_rounded,
            iconColor: AppColors.info,
            title: 'File Upload',
            subtitle: 'Camera or gallery, max 10MB',
            children: [
              // File Upload
              _buildLabel('Select File * (Max 10MB)'),
              const SizedBox(height: 6),
              _buildFileUploadSection(controller),
              const SizedBox(height: 4),
              Text(
                'Max file size limit is 10MB.',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildSectionCard(
            icon: Icons.sticky_note_2_rounded,
            iconColor: AppColors.warning,
            title: 'Notes',
            subtitle: 'Optional details about the document',
            children: [
              // Description
              _buildLabel('Notes / Description (Optional)'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: controller.descriptionController,
                hint: 'Add any details about this document...',
                maxLines: 3,
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    ),
    bottomNavigationBar: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: () => controller.uploadDocument(),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Obx(() {
            if (controller.isUploading.value) {
              return const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              );
            }
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  controller.isEditMode.value
                      ? Icons.save_rounded
                      : Icons.cloud_upload_rounded,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  controller.isEditMode.value
                      ? 'Save Changes'
                      : 'Upload Document',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    ),
  );

  Widget _buildLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 13,
      color: AppColors.textPrimary,
    ),
  );

  Widget _buildSectionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) => Container(
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              height: 16,
              width: 4,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) => Container(
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.grey.shade300),
    ),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
      ),
    ),
  );
  Widget _buildFileUploadSection(MyDocumentsController controller) => Obx(() {
    final hasFile = controller.selectedFile.value != null;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: hasFile ? Colors.green.shade300 : Colors.grey.shade300,
        ),
      ),
      child: hasFile
          ? _buildSelectedFile(controller)
          : _buildFilePickerButtons(controller),
    );
  });

  Widget _buildFilePickerButtons(MyDocumentsController controller) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _buildPickButton(
        icon: Icons.camera_alt_rounded,
        label: 'Camera',
        onTap: () => controller.pickFileFromCamera(),
      ),
      const SizedBox(width: 16),
      _buildPickButton(
        icon: Icons.photo_library_rounded,
        label: 'Gallery',
        onTap: () => controller.pickFile(),
      ),
    ],
  );

  Widget _buildPickButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      width: 100,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.green.shade700, size: 28),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.green.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildSelectedFile(MyDocumentsController controller) {
    final file = controller.selectedFile.value!;
    final isImage =
        file.path.toLowerCase().endsWith('.jpg') ||
        file.path.toLowerCase().endsWith('.jpeg') ||
        file.path.toLowerCase().endsWith('.png');

    return Row(
      children: [
        // Preview
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey.shade100,
          ),
          clipBehavior: Clip.antiAlias,
          child: isImage
              ? Image.file(file, fit: BoxFit.cover)
              : Icon(
                  _getFileIcon(file.path),
                  size: 28,
                  color: Colors.grey.shade500,
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                controller.selectedFileName.value,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                _formatFileSize(file.lengthSync()),
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close_rounded, size: 20, color: Colors.red),
          onPressed: () {
            controller.selectedFile.value = null;
            controller.selectedFileName.value = '';
          },
        ),
      ],
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  IconData _getFileIcon(String path) {
    if (path.toLowerCase().endsWith('.pdf')) {
      return Icons.picture_as_pdf_rounded;
    }
    if (path.toLowerCase().endsWith('.doc') ||
        path.toLowerCase().endsWith('.docx')) {
      return Icons.description_rounded;
    }
    if (path.toLowerCase().endsWith('.xls') ||
        path.toLowerCase().endsWith('.xlsx')) {
      return Icons.table_chart_rounded;
    }
    return Icons.insert_drive_file_rounded;
  }
}
