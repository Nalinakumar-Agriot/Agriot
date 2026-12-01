class GuidelineCategory {
  final int id;
  final String name;
  final String description;
  final bool isActive;
  final String createdAt;

  GuidelineCategory({
    required this.id,
    required this.name,
    this.description = '',
    this.isActive = true,
    this.createdAt = '',
  });

  factory GuidelineCategory.fromJson(Map<String, dynamic> json) =>
      GuidelineCategory(
        id: json['id'],
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        isActive: json['is_active'] ?? true,
        createdAt: json['created_at'] ?? '',
      );
}

class GuidelineCategoryListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<GuidelineCategory> results;

  GuidelineCategoryListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory GuidelineCategoryListResponse.fromJson(Map<String, dynamic> json) =>
      GuidelineCategoryListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => GuidelineCategory.fromJson(x))
                .toList() ??
            [],
      );
}

class Guideline {
  final int id;
  final String title;
  final String authorName;
  final String readTime;
  final String searchTags;
  final String detailedContent;
  final String createdAt;
  final int farmingSection;

  Guideline({
    required this.id,
    required this.title,
    this.authorName = '',
    this.readTime = '',
    this.searchTags = '',
    this.detailedContent = '',
    this.createdAt = '',
    this.farmingSection = 0,
  });

  factory Guideline.fromJson(Map<String, dynamic> json) => Guideline(
    id: json['id'],
    title: json['title'] ?? '',
    authorName: json['author_name'] ?? '',
    readTime: json['read_time'] ?? '',
    searchTags: json['search_tags'] ?? '',
    detailedContent: json['detailed_content'] ?? '',
    createdAt: json['created_at'] ?? '',
    farmingSection: json['farming_section'] ?? 0,
  );
}

class GuidelineListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Guideline> results;

  GuidelineListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory GuidelineListResponse.fromJson(Map<String, dynamic> json) =>
      GuidelineListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => Guideline.fromJson(x))
                .toList() ??
            [],
      );
}
