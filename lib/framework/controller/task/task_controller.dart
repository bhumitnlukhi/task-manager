import 'package:firebase/framework/provider/local_storage/local_storage.dart';
import 'package:firebase/framework/repository/task/model/task_model.dart';
import 'package:firebase/ui/utils/app_enums.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final taskController = ChangeNotifierProvider((ref) => TaskController());

class TaskController extends ChangeNotifier {

  ///Dispose Controller
  void disposeController({bool isNotify = false}) {
    if (isNotify) {
      titleController.clear();
      descriptionController.clear();
      selectedDueDate = null;
      filteredTasks = [];
      allTasks = [];
      notifyListeners();
    }
  }

  ///for edit task
  void prefilledData(String? taskUuid) {
    TaskModel task = allTasks.firstWhere((task) => task.id == taskUuid);
    if(task != null){
      titleController.text = task.title;
      descriptionController.text = task.description;
      selectedDueDate = task.dueDate;
    }
    notifyListeners();
  }



  ///task list
  List<TaskModel> allTasks = [];
  List<TaskModel> filteredTasks = [];

  ///loading variables
  bool isLoading = false;
  String? errorMessage;
  TaskFilter currentFilter = TaskFilter.all;

  void updateLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  ///form key
  final formKey = GlobalKey<FormState>();
  ///text controllers
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  ///date selection
  DateTime? selectedDueDate;

  void updateDate(DateTime? date){
    selectedDueDate = date;
    notifyListeners();
  }


  /// Set task filter
  void setFilter(TaskFilter filter) {
    currentFilter = filter;
    applyFilters();
    notifyListeners();
  }

  /// Apply current filters
  void applyFilters() {
    List<TaskModel> filtered = List.from(allTasks);

    // Apply completion filter
    switch (currentFilter) {
      case TaskFilter.completed:
        filtered = filtered.where((task) => task.isCompleted).toList();
        break;
      case TaskFilter.incomplete:
        filtered = filtered.where((task) => !task.isCompleted).toList();
        break;
      case TaskFilter.all:
      // For all tasks
        break;
    }


    // Sort by creation date
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    filteredTasks = filtered;
    notifyListeners();
  }


  ///loading task from local storage
  Future<void> loadTasks() async {
    updateLoading(true);
    errorMessage = null;

    try {
      allTasks = await getAllTasks();
      allTasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      updateLoading(false);
    }
    notifyListeners();
  }

  /// Get all tasks
  Future<List<TaskModel>> getAllTasks() async {
    try {
      return await LocalStorageService.getTasks();
    } catch (e) {
      throw Exception('Failed to load tasks: $e');
    }
  }

  ///Create task
  Future<TaskModel> createTask() async {
    try {
      final tasks = await getAllTasks();
      tasks.add(TaskModel(title: titleController.text, description: descriptionController.text,dueDate: selectedDueDate));
      await LocalStorageService.saveTasks(tasks);
      return TaskModel(title: titleController.text, description: descriptionController.text,dueDate: selectedDueDate);
    } catch (e) {
      throw Exception('Failed to create task: $e');
    }
  }

  /// Update existing task
  Future<TaskModel> updateTask({required String taskId}) async {
    try {
      final tasks = await getAllTasks();
      final index = tasks.indexWhere((task) => task.id == taskId);

      if (index != -1) {
        tasks[index] = TaskModel(title: titleController.text, description: descriptionController.text,dueDate: selectedDueDate);
        await LocalStorageService.saveTasks(tasks);
        return TaskModel(title: titleController.text, description: descriptionController.text,dueDate: selectedDueDate);
      } else {
        throw Exception('Task not found');
      }
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  /// Delete task
  Future<void> deleteTask(String taskId) async {
    try {
      final tasks = await getAllTasks();
      tasks.removeWhere((task) => task.id == taskId);
      await LocalStorageService.saveTasks(tasks);
      loadTasks();
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }

  ///  task completion status
  Future<TaskModel> taskCompletionUpdate(String taskId) async {
    try {
      final tasks = await getAllTasks();
      final index = tasks.indexWhere((task) => task.id == taskId);

      if (index != -1) {
        final updatedTask = tasks[index].copyWith(
          isCompleted: !tasks[index].isCompleted,
        );
        tasks[index] = updatedTask;
        await LocalStorageService.saveTasks(tasks);
        loadTasks();
        return updatedTask;
      } else {
        throw Exception('Task not found');
      }
    } catch (e) {
      throw Exception('Failed to toggle task: $e');
    }
  }




}