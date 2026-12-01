class MyDocument {
  final int id;
  final String title;
  final String category;
  final String? description;
  final String? fileUrl;
  final int fileSizeBytes;
  final String fileSizeDisplay;
  final String? fileType;
  final String? uuidToken;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  MyDocument({
    required this.id,
    required this.title,
    this.category = 'General',
    this.description,
    this.fileUrl,
    this.fileSizeBytes = 0,
    this.fileSizeDisplay = '0 B',
    this.fileType,
    this.uuidToken,
    this.createdAt,
    this.updatedAt,
  });

  factory MyDocument.fromJson(Map<String, dynamic> json) => MyDocument(
        id: json['id'] ?? 0,
        title: json['title'] ?? '',
        category: json['category'] ?? 'General',
        description: json['description'],
        fileUrl: json['file_url'],
        fileSizeBytes: json['file_size_bytes'] ?? 0,
        fileSizeDisplay: json['file_size_display'] ?? '0 B',
        fileType: json['file_type'],
        uuidToken: json['uuid_token'],
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'])
            : null,
        updatedAt: json['updated_at'] != null
            ? DateTime.tryParse(json['updated_at'])
            : null,
      );

  Map<String, dynamic> toJson() => {
        if (title.isNotEmpty) 'title': title,
        if (category.isNotEmpty) 'category': category,
        if (description != null && description!.isNotEmpty)
          'description': description,
      };
}

class DocumentCategory {
  final int id;
  final String documentType;
  final String name;
  final String? description;
  final bool isActive;

  DocumentCategory({
    required this.id,
    required this.documentType,
    required this.name,
    this.description,
    this.isActive = true,
  });

  factory DocumentCategory.fromJson(Map<String, dynamic> json) =>
      DocumentCategory(
        id: json['id'] ?? 0,
        documentType: json['document_type'] ?? '',
        name: json['name'] ?? '',
        description: json['description'],
        isActive: json['is_active'] ?? true,
      );
}

class DocumentSummary {
  final int totalDocuments;
  final int totalSizeBytes;
  final Map<String, int> categories;

  DocumentSummary({
    this.totalDocuments = 0,
    this.totalSizeBytes = 0,
    this.categories = const {},
  });

  factory DocumentSummary.fromJson(Map<String, dynamic> json) =>
      DocumentSummary(
        totalDocuments: json['total_documents'] ?? 0,
        totalSizeBytes: json['total_size_bytes'] ?? 0,
        categories: Map<String, int>.from(json['categories'] ?? {}),
      );
}
