import 'dart:developer';
import 'dart:io';
import 'package:sabhaya_parivar/app/data/apis/api_client/api_client.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/create_announcement_model.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/delete_announcement_model.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/get_announcements_model.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/pending_business_model.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/pending_user_list_model.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/update_announcement_model.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/user_approval_model.dart';

class AdminRepository {
  final ApiClient apiClient;

  AdminRepository({required this.apiClient});

  Future<UsersResponseModel> getPendingUserList() async {
    try {
      var response = await apiClient.buildRequest(
        RequestType.GET,
        ApiEndPoint.baseUrl + ApiEndPoint.pendingApprovalUrl,
        withoutMessage: true,
      );

      return UsersResponseModel.fromJson(response);
    } catch (error) {
      log(
        "==========Admin Repo Error in User Pending List API==========$error",
      );

      rethrow;
    }
  }

  Future<UserApprovalResponseModel> approveUser({
    required String userId,
    bool status = true,
    String? note,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'user_id': userId,
        'is_approved': status,
        'is_approve': status,
      };
      if (note != null && note.isNotEmpty) {
        data['note'] = note;
      }
      var response = await apiClient.buildRequest(
        RequestType.PUT,
        ApiEndPoint.baseUrl + ApiEndPoint.approveUserUrl,
        data: data,
        withoutMessage: true,
      );

      return UserApprovalResponseModel.fromJson(response);
    } catch (error) {
      log("==========Admin Repo Error in User Approval API==========$error");

      rethrow;
    }
  }

  /// Fetch pending business list for admin
  Future<PendingBusinessListResponse> getPendingBusinessList() async {
    try {
      var response = await apiClient.buildRequest(
        RequestType.GET,
        ApiEndPoint.baseUrl + ApiEndPoint.businessPendingListUrl,
        withoutMessage: true,
      );

      return PendingBusinessListResponse.fromJson(response);
    } catch (error) {
      log(
        "==========Admin Repo Error in Business Pending List API==========$error",
      );

      rethrow;
    }
  }

  /// Approve or decline a business
  /// [businessId] - The ID of the business to approve/decline
  /// [isApprove] - true to approve, false to decline
  /// [note] - Required note (default 'Approved' for approval, required for decline)
  Future<BusinessApprovalResponse> approveDeclineBusiness({
    required String businessId,
    required bool isApprove,
    String? note,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'business_id': businessId,
        'approve': isApprove,
      };
      if (note != null && note.isNotEmpty) {
        data['note'] = note;
      }

      var response = await apiClient.buildRequest(
        RequestType.POST,
        ApiEndPoint.baseUrl + ApiEndPoint.businessApproveDeclineUrl,
        data: data,
        withoutMessage: true,
      );

      return BusinessApprovalResponse.fromJson(response);
    } catch (error) {
      log(
        "==========Admin Repo Error in Business Approve/Decline API==========$error",
      );

      rethrow;
    }
  }

  /// Fetch announcement list for admin
  Future<GetAnnouncementsModel> getAnnouncementList() async {
    try {
      var response = await apiClient.buildRequest(
        RequestType.GET,
        ApiEndPoint.baseUrl + ApiEndPoint.announcementUrl,
        withoutMessage: true,
      );

      return GetAnnouncementsModel.fromJson(response);
    } catch (error) {
      log(
        "==========Admin Repo Error in Announcement List API==========$error",
      );

      rethrow;
    }
  }

  /// Create an announcement
  /// [title] - The title of the announcement
  /// [date] - The date of the announcement
  /// [image] - The image of the announcement
  Future<CreateAnnouncementResponse> createAnnouncement({
    required String title,
    required String date,
    required File image,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'image': [image.path], // Image must be first for MULTIPART_POST
        'title': title,
        'date': date,
      };

      var response = await apiClient.buildRequest(
        RequestType.MULTIPART_POST,
        ApiEndPoint.baseUrl + ApiEndPoint.createAnnouncementUrl,
        multipartData: data,
        withoutMessage: true,
      );

      return CreateAnnouncementResponse.fromJson(response);
    } catch (error) {
      log(
        "==========Admin Repo Error in Create Announcement API==========$error",
      );

      rethrow;
    }
  }

  Future<UpdateAnnouncementResponse> updateAnnouncement({
    required String announcementId,
    required String title,
    required String date,
    File? image,
  }) async {
    try {
      Map<String, dynamic> response;

      if (image != null) {
        // Use MULTIPART_PUT when updating with new image
        final Map<String, dynamic> data = {
          'image': [image.path], // Image must be first for MULTIPART_PUT
          'title': title,
          'date': date,
        };

        response = await apiClient.buildRequest(
          RequestType.MULTIPART_PUT,
          ApiEndPoint.baseUrl +
              ApiEndPoint.updateAnnouncementByIdUrl(announcementId),
          multipartPutData: data,
          withoutMessage: true,
        );
      } else {
        // Use regular PUT when only updating text fields
        final Map<String, dynamic> data = {'title': title, 'date': date};

        response = await apiClient.buildRequest(
          RequestType.PUT,
          ApiEndPoint.baseUrl +
              ApiEndPoint.updateAnnouncementByIdUrl(announcementId),
          data: data,
          withoutMessage: true,
        );
      }

      return UpdateAnnouncementResponse.fromJson(response);
    } catch (error) {
      log(
        "==========Admin Repo Error in Update Announcement API==========$error",
      );

      rethrow;
    }
  }

  Future<DeleteAnnouncementResponse> deleteAnnouncement({
    required String announcementId,
  }) async {
    try {
      var response = await apiClient.buildRequest(
        RequestType.DELETE,
        ApiEndPoint.baseUrl +
            ApiEndPoint.deleteAnnouncementByIdUrl(announcementId),
        withoutMessage: true,
      );

      return DeleteAnnouncementResponse.fromJson(response);
    } catch (error) {
      log(
        "==========Admin Repo Error in Delete Announcement API==========$error",
      );

      rethrow;
    }
  }
}
