import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:sabhaya_parivar/app/data/models/authModel/auth_model.dart';
import 'package:sabhaya_parivar/app/data/models/villageData/district_list_model.dart';
import 'package:sabhaya_parivar/app/data/models/villageData/sub_district_list_model.dart';
import 'package:sabhaya_parivar/app/data/models/villageData/village_list_model.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:retrofit/retrofit.dart';

part 'auth_service.g.dart';

// ignore: public_member_api_docs
Map<String, dynamic> deserializedynamic(Map<String, dynamic> json) => json;

/// Add base Url here..
@RestApi(parser: Parser.FlutterCompute)
@lazySingleton
abstract class AuthService {
  @factoryMethod
  factory AuthService(Dio dio) = _AuthService;

  @GET(ApiEndPoint.districtdata)
  Future<HttpResponse<DistrictListModel>> getDistrictListData();

  @GET(ApiEndPoint.subDistrictData)
  Future<HttpResponse<SubDistrictListModel>> getSubDistrictList(
    @Query('type') String type,
    @Query('district_id') String districtId,
  );

  @GET(ApiEndPoint.villagedata)
  Future<HttpResponse<VillageListModel>> getVillageList(
    @Query('type') String type,
    @Query('sub_district_id') String subDistrictId,
  );

  @POST(ApiEndPoint.userLogin)
  Future<AuthModel> login(
    @Field('creds') String email,
    @Field('password') String pass,
  );

  @POST(ApiEndPoint.userSignUp)
  Future<AuthData?> register({
    @Field('name') required String name,
    @Field('guj_name') required String nameInGuj,
    @Field('father_name') String? fatherName,
    @Field('guj_father_name') String? fatherNameInGuj,
    @Field('mobile') String? mobileNo,
    @Field('email') required String email,
    @Field('password') required String password,
    @Field('gender') String? gender,
    @Field('district') required String district,
    @Field('sub_district') required String subDistrict,
    @Field('village') required String area,
    @Field('onesignal_id') String? onesignalId,
  });
}

@RestApi(parser: Parser.FlutterCompute)
@lazySingleton
abstract class RefreshTokenService {
  @factoryMethod
  factory RefreshTokenService(Dio dio) = _RefreshTokenService;

  @POST(ApiEndPoint.refreshToken)
  Future<HttpResponse<dynamic>> refreshToken(@Field('user_id') String userId);
}
