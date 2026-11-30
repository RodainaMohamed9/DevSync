import '../../../core/network/api_client.dart';
import '../models/growth_plan.dart';

class GrowthRepository {
  Future<GrowthPlan> generate(String goal) async {
    final json = await ApiClient().post('/api/growth', body: {'goal': goal});
    return GrowthPlan.fromJson(json);
  }
}
