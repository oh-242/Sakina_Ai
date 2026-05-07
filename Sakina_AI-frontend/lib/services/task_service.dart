import '../models/task_item.dart';
import 'api_client.dart';

class TaskService {
  final ApiClient _api;

  TaskService(this._api);

  Future<List<TaskItem>> getTasks() async {
    final response = await _api.dio.get('/api/tasks');
    return (response.data as List).map((j) => TaskItem.fromJson(j)).toList();
  }

  Future<TaskItem> addTask(TaskItem task) async {
    final response = await _api.dio.post('/api/tasks', data: task.toJson());
    return TaskItem.fromJson(response.data);
  }

  Future<TaskItem> updateTask(String taskId, TaskItem task) async {
    final response = await _api.dio.put('/api/tasks/$taskId', data: task.toJson());
    return TaskItem.fromJson(response.data);
  }

  Future<void> deleteTask(String taskId) async {
    await _api.dio.delete('/api/tasks/$taskId');
  }

  Future<TaskItem> toggleComplete(String taskId) async {
    final response = await _api.dio.patch('/api/tasks/$taskId/complete');
    return TaskItem.fromJson(response.data);
  }
}
