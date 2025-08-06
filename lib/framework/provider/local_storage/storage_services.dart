import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';

const String localBoxKey = 'localBox';

class StorageService {
  StorageService._();

  static late Box _localBox;

  static final FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: const AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(),
  );

  static Future<void> init() async {
    _localBox = Hive.box(localBoxKey);
  }

  static Future<void> setSecure(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }

  static Future<String?> getSecure(String key) async {
    return await _secureStorage.read(key: key);
  }

  static Future<void> removeSecure(String key) async {
    await _secureStorage.delete(key: key);
  }

  static Future<void> saveList(String key, List value) async {
    await _localBox.put(key, value);
  }

  static List getList(String key, {List defaultValue = const []}) {
    return _localBox.get(key, defaultValue: defaultValue);
  }

  static Future<void> remove(String key) async {
    await _localBox.delete(key);
  }

  static Future<void> clearAll() async {
    await _localBox.clear();
    await _secureStorage.deleteAll();
    debugPrint('StorageService: Cleared all data');
  }
}
