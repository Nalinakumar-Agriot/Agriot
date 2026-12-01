class Stage {
  final int id;
  final String milestoneTitle;
  final String activityType;
  final int dayOffset;
  final String priorityLevel;
  final String createdAt;
  final int blueprint;

  Stage({
    required this.id,
    required this.milestoneTitle,
    this.activityType = '',
    this.dayOffset = 0,
    this.priorityLevel = '',
    this.createdAt = '',
    this.blueprint = 0,
  });

  factory Stage.fromJson(Map<String, dynamic> json) => Stage(
    id: json['id'],
    milestoneTitle: json['milestone_title'] ?? '',
    activityType: json['activity_type'] ?? '',
    dayOffset: json['day_offset'] ?? 0,
    priorityLevel: json['priority_level'] ?? '',
    createdAt: json['created_at'] ?? '',
    blueprint: json['blueprint'] ?? 0,
  );
}

class Blueprint {
  final int id;
  final List<Stage> stages;
  final String cropName;
  final String cultivationSeason;
  final int yieldCycleDays;
  final String createdAt;
  final dynamic farmer;

  Blueprint({
    required this.id,
    this.stages = const [],
    this.cropName = '',
    this.cultivationSeason = '',
    this.yieldCycleDays = 0,
    this.createdAt = '',
    this.farmer,
  });

  String get lifecycle => '~$yieldCycleDays days';
  String get cropType => '$cultivationSeason Crop';
  int get chores => stages.length;

  factory Blueprint.fromJson(Map<String, dynamic> json) => Blueprint(
    id: json['id'],
    stages: (json['stages'] as List<dynamic>?)
            ?.map((x) => Stage.fromJson(x))
            .toList() ??
        [],
    cropName: json['crop_name'] ?? '',
    cultivationSeason: json['cultivation_season'] ?? '',
    yieldCycleDays: json['yield_cycle_days'] ?? 0,
    createdAt: json['created_at'] ?? '',
    farmer: json['farmer'],
  );
}

class BlueprintListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Blueprint> results;

  BlueprintListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory BlueprintListResponse.fromJson(Map<String, dynamic> json) =>
      BlueprintListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => Blueprint.fromJson(x))
                .toList() ??
            [],
      );
}
