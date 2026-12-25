import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:retrofit/retrofit.dart';
import 'package:sabhaya_parivar/app/controllers/auth_controller.dart';
import 'package:sabhaya_parivar/app/data/models/authModel/auth_model.dart';
import 'package:sabhaya_parivar/app/data/models/authModel/otp_verification_forget_password_modle.dart';
import 'package:sabhaya_parivar/app/data/models/villageData/district_list_model.dart';
import 'package:sabhaya_parivar/app/data/models/villageData/register_village_model.dart';
import 'package:sabhaya_parivar/app/data/models/villageData/sub_district_list_model.dart';
import 'package:sabhaya_parivar/app/data/models/villageData/village_list_model.dart';
import 'package:sabhaya_parivar/app/data/services/authService/auth_service.dart';
import 'package:sabhaya_parivar/app/ui/widgets/family_location_picker.dart';
import 'package:sabhaya_parivar/generated/l10n.dart';

class _FakeAuthService implements AuthService {
  String? lastFetchedDistrictId;
  String? lastFetchedSubDistrictId;

  @override
  Future<HttpResponse<DistrictListModel>> getDistrictListData() async {
    return HttpResponse(
      DistrictListModel(
        status: true,
        message: 'ok',
        districts: [
          Districts(id: '6b2d4c77f248072714936b87', districtName: 'Amreli'),
          Districts(id: '6b2d4ca6f24807271493a299', districtName: 'Surat'),
        ],
      ),
      dio.Response(
        requestOptions: dio.RequestOptions(path: '/districts'),
        statusCode: 200,
      ),
    );
  }

  @override
  Future<HttpResponse<SubDistrictListModel>> getSubDistrictList(
    String type,
    String districtId,
  ) async {
    lastFetchedDistrictId = districtId;
    return HttpResponse(
      SubDistrictListModel(
        status: true,
        message: 'ok',
        subDistrict: [
          SubDistrict(id: '6b2d4c77f248072714936c2d', subDistrictName: 'Dhari'),
        ],
      ),
      dio.Response(
        requestOptions: dio.RequestOptions(path: '/sub-districts'),
        statusCode: 200,
      ),
    );
  }

  @override
  Future<HttpResponse<VillageListModel>> getVillageList(
    String type,
    String subDistrictId,
  ) async {
    lastFetchedSubDistrictId = subDistrictId;
    return HttpResponse(
      VillageListModel(
        status: true,
        message: 'ok',
        village: [
          Village(id: '6b2d4c77f248072714936b99', villageName: 'Chalala'),
        ],
      ),
      dio.Response(
        requestOptions: dio.RequestOptions(path: '/villages'),
        statusCode: 200,
      ),
    );
  }

  @override
  Future<AuthModel> login(String email, String pass) {
    throw UnimplementedError();
  }

  @override
  Future<AuthData?> register({
    required String name,
    required String nameInGuj,
    String? fatherName,
    String? fatherNameInGuj,
    String? mobileNo,
    required String email,
    required String password,
    String? gender,
    required String district,
    required String subDistrict,
    required String area,
    String? onesignalId,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  setUpAll(() async {
    await S.load(const Locale('en'));
  });

  tearDown(() {
    Get.reset();
  });

  group('Geography model ID compatibility', () {
    test('parses both integer IDs and MongoDB ObjectId strings', () {
      expect(
        Districts.fromJson({'id': 2, 'district_name': 'Amreli'}).id,
        '2',
      );
      expect(
        Districts.fromJson({
          '_id': '6b2d4c77f248072714936b87',
          'district_name': 'Amreli',
        }).id,
        '6b2d4c77f248072714936b87',
      );
      expect(
        SubDistrict.fromJson({
          'id': '6b2d4c77f248072714936c2d',
          'sub_district_name': 'Dhari',
        }).id,
        '6b2d4c77f248072714936c2d',
      );
      expect(
        Village.fromJson({
          'id': '6b2d4c77f248072714936b99',
          'village_name': 'Chalala',
        }).id,
        '6b2d4c77f248072714936b99',
      );
      final reg = RegisterVillageData.fromJson({
        'area_id': '6b2d4c77f248072714936b99',
        'area_name': 'Chalala',
        'sub_district_id': '6b2d4c77f248072714936c2d',
        'sub_district_name': 'Dhari',
        'district_id': '6b2d4c77f248072714936b87',
        'district_name': 'Amreli',
      });
      expect(reg.districtId, '6b2d4c77f248072714936b87');
      expect(reg.subDistrictId, '6b2d4c77f248072714936c2d');
      expect(reg.areaId, '6b2d4c77f248072714936b99');

      final subList = SubDistrictListModel.fromJson({
        'status': true,
        'message': 'Data Found Successfully',
        'data': [
          {'id': '6b2d4c77f248072714936b88', 'sub_district_name': 'Amreli'},
          {'id': '6b2d4c77f248072714936bd2', 'sub_district_name': 'Babra'},
          {'id': '6b2d4c77f248072714936c2d', 'sub_district_name': 'Dhari'},
        ],
      });
      expect(subList.subDistrict?.length, 3);
      expect(subList.subDistrict?.first.id, '6b2d4c77f248072714936b88');
      expect(subList.subDistrict?.first.subDistrictName, 'Amreli');

      final regResponse = AuthData.fromJson({
        'status': true,
        'message': 'Registration successful',
        'data': {'id': '6b2d5365cb22ac661905331b'},
      });
      expect(regResponse.status, isTrue);
      expect(regResponse.data.id, '6b2d5365cb22ac661905331b');

      final loginResponse = AuthModel.fromJson({
        'status': true,
        'message': 'Login successful',
        'token': 'jwt-token',
        'is_admin': false,
        'user_id': '6b2d5365cb22ac661905331b',
      });
      expect(loginResponse.status, isTrue);
      expect(loginResponse.token, 'jwt-token');

      final otpResponse = VerifyOtpResponse.fromJson({
        'status': true,
        'message': 'OTP verified successfully',
        'token': 'jwt-token',
        'user_id': '6b2d5365cb22ac661905331b',
      });
      expect(otpResponse.status, isTrue);
      expect(otpResponse.userId, '6b2d5365cb22ac661905331b');
    });
  });

  group('FamilyLocationPicker dropdowns', () {
    testWidgets('selects District, Taluka, Village via dropdown sheets with ObjectIds', (
      tester,
    ) async {
      final service = _FakeAuthService();
      final controller = AuthController(service);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(400, 812),
          builder: (_, __) => GetMaterialApp(
            localizationsDelegates: const [S.delegate],
            supportedLocales: S.delegate.supportedLocales,
            home: Scaffold(
              body: FamilyLocationPicker(
                controller: controller,
                districtLabel: 'District',
                talukaLabel: 'Taluka',
                villageLabel: 'Village',
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // All three start with dropdown placeholders and zero manual TextFormFields.
      expect(find.text('Select district'), findsOneWidget);
      expect(find.text('Select taluka'), findsOneWidget);
      expect(find.text('Select village'), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);

      // Select District (Amreli).
      await tester.tap(find.text('District'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Amreli'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(controller.selectedDistrict.value, '6b2d4c77f248072714936b87');
      expect(service.lastFetchedDistrictId, '6b2d4c77f248072714936b87');

      // Select Taluka (Dhari).
      await tester.tap(find.text('Taluka'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Dhari'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(controller.selectedSubDistrict.value, '6b2d4c77f248072714936c2d');
      expect(service.lastFetchedSubDistrictId, '6b2d4c77f248072714936c2d');

      // Select Village (Chalala).
      await tester.tap(find.text('Village'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Chalala'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(controller.selectedVillage.value, '6b2d4c77f248072714936b99');

      controller.onClose();
    });
  });
}
