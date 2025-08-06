import 'package:firebase/framework/provider/local_storage/storage_services.dart';
import 'package:firebase/framework/repository/task/model/task_model.dart';
import 'package:firebase/ui/utils/app_constants.dart';


///  for handling local data storage
class LocalStorageService {

  /// Save user token securely with flutter secure storage
  static Future<void> saveUserToken(String token) async {
    await StorageService.setSecure(AppConstants.userTokenKey, token);
  }

  /// Get saved user token
  static Future<String?> getUserToken() async {
    return await StorageService.getSecure(AppConstants.userTokenKey);
  }

  /// Save tasks list
  static Future<void> saveTasks(List<TaskModel> tasks) async {
    final List<Map<String, dynamic>> jsonList =
    tasks.map((e) => e.toJson()).toList();
    await StorageService.saveList(AppConstants.tasksKey, jsonList);
  }

  /// Get saved tasks
  static Future<List<TaskModel>> getTasks() async {
    final List rawList = StorageService.getList(AppConstants.tasksKey);
    if (rawList.isNotEmpty) {
      return rawList
          .map((item) => TaskModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    return [];
  }

  /// Clear all user data
  static Future<void> clearUserData() async {
    await StorageService.removeSecure(AppConstants.userDataKey);
    await StorageService.removeSecure(AppConstants.userTokenKey);
    await StorageService.remove(AppConstants.tasksKey);
  }
}