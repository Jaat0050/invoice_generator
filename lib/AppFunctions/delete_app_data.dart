import '../AppData/local/constants.dart';
import '../AppData/local/secure_storage_service.dart';
import '../AppData/local/shared_pref_helper.dart';

Future<void> deleteAppDataFunction() async {
  constant.resetSession();
  await SecureStorageService().clearAll();
  await SharedPreferencesHelper.clearSharedPreferences();
}
