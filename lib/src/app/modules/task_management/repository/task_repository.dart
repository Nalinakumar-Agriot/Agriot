import 'dart:convert';
import 'package:get/get.dart';
import '../../../service/http/http_service.dart';
import '../../forming/model/crop_split_model.dart';
import '../../forming/model/crew_task_model.dart';

class TaskCategory {
  final int id;
  final String name;
  final bool isFarmRequired;
  final bool isCropRequired;

  TaskCategory({
    required this.id,
    required this.name,
    this.isFarmRequired = false,
    this.isCropRequired = false,
  });

  factory TaskCategory.fromJson(Map<String, dynamic> json) => TaskCategory(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    isFarmRequired: json['is_farm_required'] ?? false,
    isCropRequired: json['is_crop_required'] ?? false,
  );
}

class TaskPriority {
  final int id;
  final String name;

  TaskPriority({required this.id, required this.name});

  factory TaskPriority.fromJson(Map<String, dynamic> json) =>
      TaskPriority(id: json['id'] ?? 0, name: json['name'] ?? '');
}

class TaskRepository {
  final HttpService _httpService = Get.find();

  Future<CrewTaskListResponse> getTasks({
    int? farmId,
    int? cropSplitId,
    String? status,
    List<String>? statuses,
    String? priority,
    int? workerId,
    String? workerName,
    String? taskType,
    String? search,
    String? dateFrom,
    String? dateTo,
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (farmId != null && farmId > 0) query += '&farm_id=$farmId';
      if (cropSplitId != null) query += '&crop_split_id=$cropSplitId';
      if (status != null && status.isNotEmpty && status != 'All') {
        query += '&status=${Uri.encodeQueryComponent(status)}';
      }
      if (statuses != null && statuses.isNotEmpty) {
        query += '&status_in=${Uri.encodeQueryComponent(statuses.join(','))}';
      }
      if (priority != null && priority.isNotEmpty && priority != 'All') {
        query += '&priority=${Uri.encodeQueryComponent(priority)}';
      }
      if (workerId != null) query += '&worker_id=$workerId';
      if (workerName != null && workerName.isNotEmpty && workerName != 'All') {
        query += '&worker_name=${Uri.encodeQueryComponent(workerName)}';
      }
      if (taskType != null && taskType.isNotEmpty && taskType != 'all') {
        query += '&task_type=${Uri.encodeQueryComponent(taskType)}';
      }
      if (search != null && search.trim().isNotEmpty) {
        query += '&search=${Uri.encodeQueryComponent(search.trim())}';
      }
      if (dateFrom != null && dateFrom.isNotEmpty) {
        query += '&date_from=$dateFrom';
      }
      if (dateTo != null && dateTo.isNotEmpty) {
        query += '&date_to=$dateTo';
      }
      final response = await _httpService.get('/tasks/$query');
      return CrewTaskListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load tasks: $e');
    }
  }

  Future<Map<String, dynamic>> createTask({
    required String title,
    String? description,
    required String priority,
    required String workTimeline,
    String status = 'Pending',
    int? farmId,
    int? associatedSplit,
    int? assignedWorker,
    List<int>? assignedWorkers,
    int? taskCategory,
    int? priorityLevel,
    String? startDate,
    String? endDate,
    String? startTime,
    String? endTime,
    double? totalHours,
    double? actualHours,
    String recurrenceType = 'Single Day',
    List<String>? selectedDates,
    List<int>? selectedWeekdays,
  }) async {
    try {
      final body = <String, dynamic>{
        'title': title,
        'priority': priority,
        'work_timeline': workTimeline,
        'status': status,
        'recurrence_type': recurrenceType,
      };
      if (description != null && description.isNotEmpty) {
        body['description'] = description;
      }
      if (farmId != null) body['farm'] = farmId;
      if (associatedSplit != null) body['associated_split'] = associatedSplit;
      if (assignedWorker != null) body['assigned_worker'] = assignedWorker;
      if (assignedWorkers != null && assignedWorkers.isNotEmpty) {
        body['assigned_workers'] = assignedWorkers;
      }
      if (taskCategory != null) body['task_category'] = taskCategory;
      if (priorityLevel != null) body['priority_level'] = priorityLevel;
      if (startDate != null && startDate.isNotEmpty) {
        body['start_date'] = startDate;
      }
      if (endDate != null && endDate.isNotEmpty) body['end_date'] = endDate;
      if (startTime != null && startTime.isNotEmpty) {
        body['start_time'] = startTime;
      }
      if (endTime != null && endTime.isNotEmpty) body['end_time'] = endTime;
      if (totalHours != null) body['total_hours'] = totalHours;
      if (actualHours != null) body['actual_hours'] = actualHours;
      if (selectedDates != null) body['selected_dates'] = selectedDates;
      if (selectedWeekdays != null) {
        body['selected_weekdays'] = selectedWeekdays;
      }

      final response = await _httpService.post('/tasks/', body);
      final resBody = json.decode(response.body);
      if (response.statusCode >= 400) {
        final errorMsg = resBody is Map
            ? resBody.entries.map((e) => '${e.key}: ${e.value}').join('\n')
            : 'Failed to create task';
        throw Exception(errorMsg);
      }
      return resBody;
    } catch (e) {
      throw Exception('Failed to create task: $e');
    }
  }

  Future<Map<String, dynamic>> updateTask({
    required int taskId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await _httpService.patch('/tasks/$taskId/', data);
      final resBody = json.decode(response.body);
      if (response.statusCode >= 400) {
        final errorMsg = resBody is Map
            ? resBody.entries.map((e) => '${e.key}: ${e.value}').join('\n')
            : 'Failed to update task';
        throw Exception(errorMsg);
      }
      return resBody;
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  Future<void> deleteTask(int taskId) async {
    try {
      final response = await _httpService.delete('/tasks/$taskId/');
      if (response.statusCode >= 400) {
        throw Exception('Failed to delete task');
      }
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }

  Future<void> updateTaskStatus({
    required int taskId,
    required String status,
  }) async {
    try {
      await _httpService.patch('/tasks/$taskId/', {'status': status});
    } catch (e) {
      throw Exception('Failed to update task status: $e');
    }
  }

  Future<List<TaskCategory>> getTaskCategories() async {
    try {
      final response = await _httpService.get('/dropdowns/task-categories/');
      final List data = json.decode(response.body);
      return data.map((e) => TaskCategory.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load task categories: $e');
    }
  }

  Future<List<TaskPriority>> getTaskPriorities() async {
    try {
      final response = await _httpService.get('/dropdowns/task-priorities/');
      final List data = json.decode(response.body);
      return data.map((e) => TaskPriority.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load task priorities: $e');
    }
  }

  Future<CropSplitListResponse> getCropSplits({required int farmId}) async {
    try {
      final response = await _httpService.get(
        '/crop-splits/?farm_id=$farmId&is_active=true',
      );
      return CropSplitListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load crop splits: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddCategory(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-task-category/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to add category: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddPriority(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-task-priority/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to add priority: $e');
    }
  }
}
