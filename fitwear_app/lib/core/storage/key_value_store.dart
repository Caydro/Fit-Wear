import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Non-secret settings (language, theme, cached config). Wraps
/// shared_preferences so the package can be replaced in this one file.
abstract interface class KeyValueStore {
  String? getString(String key);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
}

/// Small settings kept on the phone. Never for secrets.
@LazySingleton(as: KeyValueStore)
class SharedPreferencesStore implements KeyValueStore {
  SharedPreferencesStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}
