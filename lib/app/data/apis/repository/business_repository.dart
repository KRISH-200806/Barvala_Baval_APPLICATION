import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart' show CancelToken;

import 'package:sabhaya_parivar/app/data/apis/api_client/api_client.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/data/models/businessModel/all_business_get_model.dart';
import 'package:sabhaya_parivar/app/data/models/business_model/business_creation_model.dart';
import 'package:sabhaya_parivar/app/data/models/business_model/category_model.dart';
import 'package:sabhaya_parivar/app/data/models/business_model/sub_catrgory_model.dart';

class BusinessRepository {
  final ApiClient apiClient;

  BusinessRepository({required this.apiClient});

  Future<BusinessAdvertisementResponse> advertisementApi({
    String? villageId,
    String? businessId,
    String? name,
    int page = 1,
    int pageSize = 10,
    CancelToken? cancelToken,
  }) async {
    try {
      List<String> queryParams = [];

      if (businessId != null && businessId.isNotEmpty) {
        queryParams.add('business=${Uri.encodeQueryComponent(businessId)}');
      }
      if (villageId != null && villageId.isNotEmpty) {
        queryParams.add('village=${Uri.encodeQueryComponent(villageId)}');
      }
      if (name != null && name.isNotEmpty) {
        queryParams.add('search=${Uri.encodeQueryComponent(name)}');
      }
      queryParams.add('page=$page');
      queryParams.add('page_size=$pageSize');

      // Build URL with query parameters
      String url = ApiEndPoint.baseUrl + ApiEndPoint.getBusinesses;
      if (queryParams.isNotEmpty) {
        url += '?${queryParams.join('&')}';
      }

      log("==========Business Advertisement API URL==========$url");

      final response = await apiClient.buildRequest(
        RequestType.GET,
        url,
        withoutMessage: true,
        cancelToken: cancelToken,
      );

      return BusinessAdvertisementResponse.fromJson(response);
    } catch (error) {
      log("==========Repo Error in Advertisement API==========$error");
      rethrow;
    }
  }

  Future<MainCategoryResponse> mainCategoryApi() async {
    try {
      final String url = ApiEndPoint.baseUrl + ApiEndPoint.mainCategoryUrl;

      final response = await apiClient.buildRequest(
        RequestType.GET,
        url,
        withoutMessage: true,
      );

      return MainCategoryResponse.fromJson(response);
    } catch (error) {
      log("==========Repo Error in Main Category API==========$error");
      rethrow;
    }
  }

  Future<SubCategoryResponse> subCategoryApi({required String id}) async {
    try {
      final String url =
          "${ApiEndPoint.baseUrl}${ApiEndPoint.subCategoryUrl}$id/";

      log("==========Sub Category API URL==========$url");

      final response = await apiClient.buildRequest(
        RequestType.GET,
        url,
        withoutMessage: true,
      );

      log("==========Sub Category API Response==========$response");

      return SubCategoryResponse.fromJson(response);
    } catch (error) {
      log("==========Repo Error in Sub Category API==========$error");
      rethrow;
    }
  }

  Future<BusinessCreateResponse> createBusinessApi({
    required String name,
    required String category,
    required String subCategory,
    required String address,
    required String phone,
    required String whatsapp,
    File? banner,
  }) async {
    try {
      final String url = ApiEndPoint.baseUrl + ApiEndPoint.createBusinessUrl;

      final Map<String, dynamic> multipartData = {
        'name': name,
        'category': category,
        'sub_category': subCategory,
        'address': address,
        'phone': phone,
        'whatsapp': whatsapp,
      };

      if (banner != null) {
        multipartData['banner'] = [banner.path];
      }

      log("==========Create Business API URL==========$url");

      final response = await apiClient.buildRequest(
        RequestType.MULTIPART_POST,
        url,
        multipartData: multipartData,
        withoutMessage: true,
      );

      log("==========Create Business API Response==========$response");

      return BusinessCreateResponse.fromJson(response);
    } catch (error) {
      log("==========Repo Error in Create Business API==========$error");
      rethrow;
    }
  }

  Future<BusinessCreateResponse> updateBusinessApi({
    required String businessId,
    required String name,
    required String category,
    required String subCategory,
    required String address,
    required String phone,
    required String whatsapp,
    File? banner, // Made optional for edit mode
  }) async {
    try {
      final String url =
          ApiEndPoint.baseUrl + ApiEndPoint.updateBusinessByIdUrl(businessId);

      final Map<String, dynamic> multipartData = {
        'name': name,
        'category': category,
        'sub_category': subCategory,
        'address': address,
        'phone': phone,
        'whatsapp': whatsapp,
      };

      // Only include banner if a new one was selected
      if (banner != null) {
        multipartData['banner'] = [banner.path];
      }

      log("==========Update Business API URL===========$url");

      final response = await apiClient.buildRequest(
        RequestType.MULTIPART_PUT,
        url,
        multipartPutData: multipartData,
        withoutMessage: true,
      );

      log("==========Update Business API Response===========$response");

      return BusinessCreateResponse.fromJson(response);
    } catch (error) {
      log("==========Repo Error in Update Business API===========$error");
      rethrow;
    }
  }

  Future<BusinessCreateResponse> deleteBusinessApi({
    required String businessId,
  }) async {
    try {
      final String url =
          ApiEndPoint.baseUrl + ApiEndPoint.deleteBusinessByIdUrl(businessId);

      log("==========Delete Business API URL===========$url");

      final response = await apiClient.buildRequest(
        RequestType.DELETE,
        url,
        withoutMessage: true,
      );

      log("==========Delete Business API Response===========$response");

      return BusinessCreateResponse.fromJson(response);
    } catch (error) {
      log("==========Repo Error in Delete Business API===========$error");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> reportBusinessApi({
    required String businessId,
    required String reason,
    required String description,
  }) async {
    try {
      final String url = ApiEndPoint.baseUrl + ApiEndPoint.reportBusinessUrl;

      final Map<String, dynamic> data = {
        'business_id': businessId,
        'reason': reason,
        'description': description,
      };

      log("==========Report Business API URL===========$url");
      log("==========Report Business Request Body=======$data");

      final response = await apiClient.buildRequest(
        RequestType.POST,
        url,
        data: data,
        withoutMessage: true,
      );

      log("==========Report Business API Response=======$response");

      return response;
    } catch (error) {
      log("==========Repo Error in Report Business API===$error");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getBusinessReportsApi({int page = 1}) async {
    try {
      final String url =
          '${ApiEndPoint.baseUrl}${ApiEndPoint.getBusinessReportsUrl}?page=$page';
      final response = await apiClient.buildRequest(
        RequestType.GET,
        url,
        withoutMessage: true,
      );
      return response;
    } catch (error) {
      log("==========Repo Error in Get Business Reports API===$error");
      rethrow;
    }
  }
}
