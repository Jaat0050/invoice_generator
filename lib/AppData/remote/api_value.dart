import '../local/constants.dart';
import '../userData/model/user_data_model.dart';
import '../userData/repo/get_user_data.dart';

class ApiValue {
  static final ApiValue _instance = ApiValue._internal();
  factory ApiValue() => _instance;
  ApiValue._internal();

  Future<BusinessModel> fetchActiveBusiness() => getUserData.getActiveBusiness();

  Future<BusinessModel> saveBusinessProfile(BusinessModel updated) => getUserData.updateBusiness(updated);

  Future<void> signOutUser() => getUserData.logout();

  void markAllTabsDirty() {
    constant.isHomeChanged = true;
    constant.isInvoicesChanged = true;
    constant.isCustomersChanged = true;
    constant.isBusinessChanged = true;
  }
}

final ApiValue apiValue = ApiValue();
