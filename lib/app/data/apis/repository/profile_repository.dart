import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:baravala_baval/app/data/apis/api_client/api_client.dart';
import 'package:baravala_baval/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:baravala_baval/app/data/models/profile/member_details_model.dart';
import 'package:baravala_baval/app/data/models/profile/profile_complete_model.dart';
import 'package:baravala_baval/app/data/models/profile/profile_model.dart';
import 'package:baravala_baval/app/data/models/profile/update_profile_model.dart';
import 'package:baravala_baval/app/data/models/profile/user_profile_model.dart';

class ProfileRepository {
  final ApiClient apiClient;

  ProfileRepository({required this.apiClient});

  Future<UserListResponse> profileApi(
    String? villageId, {
    String? name,
    String? businessId,
    String? categoryId,
    String? subCategoryId,
    int page = 1,
    int pageSize = 10,
    CancelToken? cancelToken,
  }) async {
    try {
      List<String> queryParams = [];

      if (villageId != null && villageId.isNotEmpty) {
        queryParams.add('village=${Uri.encodeQueryComponent(villageId)}');
      }
      if (businessId != null && businessId.isNotEmpty) {
        queryParams.add('business=${Uri.encodeQueryComponent(businessId)}');
      }
      if (categoryId != null && categoryId.isNotEmpty) {
        queryParams.add('category=${Uri.encodeQueryComponent(categoryId)}');
      }
      if (subCategoryId != null && subCategoryId.isNotEmpty) {
        queryParams.add(
          'sub_category=${Uri.encodeQueryComponent(subCategoryId)}',
        );
      }
      if (name != null && name.isNotEmpty) {
        queryParams.add('name=${Uri.encodeQueryComponent(name)}');
      }
      queryParams.add('page=$page');
      queryParams.add('page_size=$pageSize');

      final String url =
          ApiEndPoint.baseUrl +
          ApiEndPoint.userdetailsUrl +
          (queryParams.isNotEmpty ? '?${queryParams.join('&')}' : '');

      log("===================Profile. Url===========$url");

      var response = await apiClient.buildRequest(
        RequestType.GET,
        url,
        withoutMessage: true,
        cancelToken: cancelToken,
      );

      // Building this string for a large list is costly: debug builds only.
      if (kDebugMode) {
        log('==============Members Data: ${response['users_data']}');
      }

      return UserListResponse.fromJson(response);
    } catch (error) {
      log("==========Auth Repo Error in Members API==========$error");

      rethrow;
    }
  }

  Future<UserDataResponse> userProfileApi() async {
    try {
      var response = await apiClient.buildRequest(
        RequestType.GET,
        ApiEndPoint.baseUrl + ApiEndPoint.profileUrl,
        withoutMessage: true,
      );

      log('==============Users Profile Data: ${response['member_data']}');

      return UserDataResponse.fromJson(response);
    } catch (error) {
      log("==========Auth Repo Error in User Profile API==========$error");

      rethrow;
    }
  }

  Future<ProfileCompleteModel> profileCompleteApi() async {
    try {
      var response = await apiClient.buildRequest(
        RequestType.GET,
        ApiEndPoint.baseUrl + ApiEndPoint.profileCompleteUrl,
        withoutMessage: true,
      );

      return ProfileCompleteModel.fromJson(response);
    } catch (error) {
      log(
        "==========Auth Repo Error in User Profile Complete API==========$error",
      );

      rethrow;
    }
  }

  Future<UpdateProfileModel> updateProfileApi({
    required String name,
    String? fatherName,
    required String email,
    String? bloodGroup,
    required String residentAddress,
    required dynamic district,
    required dynamic subDistrict,
    required dynamic villageName,
    required String phoneNumber,
    required String dateOfBirth,
    required String education,
    dynamic gender,
    required dynamic profileImage,
    required String nameGuj,
    String? fatherNameGuj,
  }) async {
    try {
      final Map<String, dynamic> updateData = {
        'profile_image': profileImage,
        'name': name,
        'email': email,
        'blood_group':
            (bloodGroup != null &&
                bloodGroup.trim().isNotEmpty &&
                bloodGroup.toLowerCase() != 'null' &&
                bloodGroup.toLowerCase() != 'unknown')
            ? bloodGroup.trim()
            : null,
        'resident_address': residentAddress,
        'district': district,
        'sub_district': subDistrict,
        'village': villageName,
        'phone_number': phoneNumber,
        'date_of_birth': dateOfBirth,
        'education': education,
        'guj_name': nameGuj,
      };

      if (gender != null) {
        if (gender is bool) {
          updateData['gender'] = gender ? 'Male' : 'Female';
        } else {
          final str = gender.toString().trim().toLowerCase();
          updateData['gender'] =
              (str == 'female' || str == 'false' || str == '0')
              ? 'Female'
              : 'Male';
        }
      }

      if (fatherName != null && fatherName.trim().isNotEmpty) {
        updateData['father_name'] = fatherName.trim();
      }
      if (fatherNameGuj != null && fatherNameGuj.trim().isNotEmpty) {
        updateData['guj_father_name'] = fatherNameGuj.trim();
      }

      var response = await apiClient.buildRequest(
        RequestType.MULTIPART_PUT,
        ApiEndPoint.baseUrl + ApiEndPoint.updateProfileUrl,
        multipartPutData: updateData,
        withoutMessage: false,
      );

      return UpdateProfileModel.fromJson(response);
    } catch (error) {
      log("==========Auth Repo Error in Update Profile API==========$error");
      rethrow;
    }
  }

  Future<MemberDetailsResponse> memberDetailsByIdApi(String memberId) async {
    try {
      var response = await apiClient.buildRequest(
        RequestType.GET,
        ApiEndPoint.baseUrl + ApiEndPoint.memberDetailsByIdUrl(memberId),
        withoutMessage: true,
      );

      log('==============Member Details Data: ${response['user_data']}');

      return MemberDetailsResponse.fromJson(response);
    } catch (error) {
      log("==========Auth Repo Error in Member Details API==========$error");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> blockMemberApi({
    required dynamic memberId,
  }) async {
    try {
      final String url = ApiEndPoint.baseUrl + ApiEndPoint.blockMemberUrl;
      final Map<String, dynamic> data = {
        'blocked_id': memberId,
        'action': 'block',
      };

      log("==========Block Member API URL===========$url");
      log("==========Block Member Request Body=======$data");

      final response = await apiClient.buildRequest(
        RequestType.POST,
        url,
        data: data,
        withoutMessage: true,
      );

      log("==========Block Member API Response=======$response");

      return response;
    } catch (error) {
      log("==========Profile Repo Error in Block Member API===$error");
      rethrow;
    }
  }
}
