import '../../../../../AppData/userData/model/user_data_model.dart';
import '../../../../../AppData/userData/repo/get_user_data.dart';

class OnboardingRepository {
  Future<BusinessModel> getCurrentBusiness() => getUserData.getActiveBusiness();

  Future<BusinessModel> saveBusinessSetup(BusinessModel updated) => getUserData.updateBusiness(updated);
}
