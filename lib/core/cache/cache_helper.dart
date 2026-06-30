import 'package:shared_preferences/shared_preferences.dart';

class CacheHelper {
  static late final SharedPreferences sharedPreferences ;

  static Future<void> init() async
  {
    sharedPreferences = await SharedPreferences.getInstance();
  }

  static Future<bool> saveData ({
    required String key,
    required dynamic value,
  }) async
  {
    // Saving a null value used to fall through to setDouble(key, null) and
    // throw at runtime (e.g. when refreshToken/userId come back as null).
    // Treat null as "no value" and just clear the key instead of crashing.
    if (value == null) {
      return await sharedPreferences.remove(key);
    }
    if (value is String ) {
      return await sharedPreferences.setString(key, value);
    }
    if (value is int ) {
      return await sharedPreferences.setInt(key, value);
    }
    if (value is bool ) {
      return await sharedPreferences.setBool(key, value);
    }
    if (value is double) {
      return await sharedPreferences.setDouble(key, value);
    }

    throw ArgumentError('Unsupported cache value type: ${value.runtimeType}');
  }

  static dynamic getData({required String key})
  {
    return sharedPreferences.get(key);
  }

  static Future<bool> removeData
      ({
    required String key
  })async
  {
    return await sharedPreferences.remove(key);
  }



}