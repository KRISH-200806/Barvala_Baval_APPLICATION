import 'dart:developer';
import 'package:sabhaya_parivar/app/data/apis/api_client/api_client.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/data/models/villageData/register_village_model.dart';

class VillageRepository {
  final ApiClient apiClient;

  VillageRepository({required this.apiClient});

  Future<RegisterVillageModel> registerVillageApi() async {
    try {
      var response = await apiClient.buildRequest(
        RequestType.GET,
        ApiEndPoint.baseUrl + ApiEndPoint.registerVillageUrl,
        withoutMessage: true,
      );

      return RegisterVillageModel.fromJson(response);
    } catch (error) {
      log("==========Auth Repo Error in Register Village API==========$error");
      rethrow;
    }
  }
}
