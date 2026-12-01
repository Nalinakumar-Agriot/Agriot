import 'dart:io';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../../../core/app_colors.dart';
import '../../model/my_document_model.dart';

class DocumentPreviewView extends StatefulWidget {
  final MyDocument document;

  /// Local file to preview instead of downloading from [MyDocument.fileUrl]
  final String? filePath;

  const DocumentPreviewView({super.key, required this.document, this.filePath});

  @override
  State<DocumentPreviewView> createState() => _DocumentPreviewViewState();
}

class _DocumentPreviewViewState extends State<DocumentPreviewView> {
  bool _isDownloading = false;
  double _downloadProgress = 0;
  String? _localPdfPath;

  @override
  void initState() {
    super.initState();
    if (widget.filePath != null && widget.filePath!.isNotEmpty) {
      _localPdfPath = widget.filePath;
    } else if (widget.document.fileType?.contains('pdf') == true &&
        widget.document.fileUrl != null) {
      _downloadPdfForPreview();
    }
  }

  Future<void> _downloadPdfForPreview() async {
    try {
      final response = await http.get(Uri.parse(widget.document.fileUrl!));
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/temp_preview_${widget.document.id}.pdf');
      await file.writeAsBytes(response.bodyBytes);
      setState(() => _localPdfPath = file.path);
    } catch (e) {
      // silent — will show download option instead
    }
  }

  bool get _isPdf => widget.document.fileType?.contains('pdf') == true;
  bool get _isImage {
    final ft = widget.document.fileType?.toLowerCase() ?? '';
    return ft.contains('jpg') ||
        ft.contains('jpeg') ||
        ft.contains('png') ||
        ft.contains('gif') ||
        ft.contains('webp');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,

    appBar: CustomAppBar(titleText: widget.document.title),

    body: Column(
      children: [
        // Preview area
        Expanded(child: _buildPreview()),
        // Info bar
        _buildInfoBar(),
      ],
    ),
  );

  bool get _isLocal => widget.filePath != null && widget.filePath!.isNotEmpty;

  Widget _buildPreview() {
    final url = widget.document.fileUrl;
    if (!_isLocal && (url == null || url.isEmpty)) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_off_rounded, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('No file available', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    if (_isPdf) {
      return _buildPdfPreview();
    }

    if (_isImage) {
      return _buildImagePreview();
    }

    // Unsupported — show file info + download
    return _buildUnsupportedPreview();
  }

  Widget _buildPdfPreview() {
    if (_localPdfPath != null) {
      return PDFView(filePath: _localPdfPath!);
    }
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LoadingAnimationWidget.hexagonDots(color: Colors.white, size: 40),
          const SizedBox(height: 16),
          const Text(
            'Loading PDF...',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    if (_isLocal) {
      return Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: Image.file(
            File(widget.filePath!),
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.broken_image_outlined,
              size: 64,
              color: Colors.grey,
            ),
          ),
        ),
      );
    }
    return Center(
      child: InteractiveViewer(
        minScale: 0.5,
        maxScale: 4.0,
        child: CachedNetworkImage(
          imageUrl: widget.document.fileUrl!,
          fit: BoxFit.contain,
          placeholder: (_, __) =>
              LoadingAnimationWidget.hexagonDots(color: Colors.white, size: 40),
          errorWidget: (_, __, ___) => const Icon(
            Icons.broken_image_outlined,
            size: 64,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildUnsupportedPreview() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(_getIcon(), size: 80, color: Colors.grey.shade400),
        const SizedBox(height: 16),
        Text(
          widget.document.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          widget.document.fileSizeDisplay,
          style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: _isDownloading ? null : _downloadFile,
          icon: const Icon(Icons.download_rounded, size: 20),
          label: const Text('Download to View'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      ],
    ),
  );

  Widget _buildInfoBar() => Container(
    color: Colors.grey.shade900,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      children: [
        Icon(_getIcon(), color: Colors.grey.shade400, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.document.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '${widget.document.category} • ${widget.document.fileSizeDisplay}',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
              ),
            ],
          ),
        ),
        if (_isDownloading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              value: _downloadProgress > 0 ? _downloadProgress : null,
              strokeWidth: 2,
              color: Colors.green,
            ),
          )
        else if (widget.document.fileUrl != null &&
            widget.document.fileUrl!.isNotEmpty)
          IconButton(
            icon: const Icon(
              Icons.download_rounded,
              color: Colors.green,
              size: 22,
            ),
            onPressed: _downloadFile,
            tooltip: 'Download',
          ),
      ],
    ),
  );

  Future<void> _downloadFile() async {
    final url = widget.document.fileUrl;
    if (url == null) return;

    setState(() {
      _isDownloading = true;
      _downloadProgress = 0;
    });

    try {
      // Request storage permission
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          // Try manage external storage for Android 11+
          final manageStatus = await Permission.manageExternalStorage.request();
          if (!manageStatus.isGranted) {
            _showError(
              'Storage permission denied. Please grant permission in Settings.',
            );
            return;
          }
        }
      }

      // Download file
      final request = http.Request('GET', Uri.parse(url));
      final streamedResponse = await http.Client().send(request);
      final contentLength = streamedResponse.contentLength ?? 0;

      List<int> bytes = [];
      int received = 0;

      await for (final chunk in streamedResponse.stream) {
        bytes.addAll(chunk);
        received += chunk.length;
        if (contentLength > 0) {
          setState(() => _downloadProgress = received / contentLength);
        }
      }

      // Determine save directory
      Directory saveDir;
      if (Platform.isAndroid) {
        // Use Download directory
        saveDir = Directory('/storage/emulated/0/Download');
        if (!await saveDir.exists()) {
          saveDir = await getApplicationDocumentsDirectory();
        }
      } else {
        saveDir = await getApplicationDocumentsDirectory();
      }

      // Build filename
      final ext = widget.document.fileType?.isNotEmpty == true
          ? widget.document.fileType!
          : '.bin';
      final safeName = widget.document.title.replaceAll(
        RegExp(r'[<>:"/\\|?*]'),
        '_',
      );
      final fileName = '$safeName$ext';
      final file = File('${saveDir.path}/$fileName');

      await file.writeAsBytes(bytes);

      setState(() => _isDownloading = false);

      _showSuccess('Downloaded to: ${file.path}');
    } catch (e) {
      setState(() => _isDownloading = false);
      _showError('Download failed: $e');
    }
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'Download Complete',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade800,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
      borderRadius: 10,
      duration: const Duration(seconds: 4),
    );
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade800,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
      borderRadius: 10,
      duration: const Duration(seconds: 4),
    );
  }

  IconData _getIcon() {
    final ft = widget.document.fileType?.toLowerCase() ?? '';
    if (ft.contains('pdf')) return Icons.picture_as_pdf_rounded;
    if (ft.contains('jpg') || ft.contains('jpeg') || ft.contains('png')) {
      return Icons.image_rounded;
    }
    if (ft.contains('doc') || ft.contains('docx')) {
      return Icons.description_rounded;
    }
    if (ft.contains('xls') || ft.contains('xlsx')) {
      return Icons.table_chart_rounded;
    }
    return Icons.insert_drive_file_rounded;
  }
}
