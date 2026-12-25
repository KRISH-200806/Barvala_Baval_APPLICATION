import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:retrofit/retrofit.dart';
import 'package:baravala_baval/app/controllers/auth_controller.dart';
import 'package:baravala_baval/app/data/models/authModel/auth_model.dart';
import 'package:baravala_baval/app/data/models/villageData/district_list_model.dart';
import 'package:baravala_baval/app/data/models/villageData/sub_district_list_model.dart';
import 'package:baravala_baval/app/data/models/villageData/village_list_model.dart';
import 'package:baravala_baval/app/data/services/authService/auth_service.dart';
import 'package:baravala_baval/app/routes/app_routes.dart';
import 'package:baravala_baval/app/ui/pages/authentication/sign_in_screen.dart';
import 'package:baravala_baval/app/ui/pages/authentication/sign_up_screen.dart';
import 'package:baravala_baval/app/utils/helpers/injectable/injectable.dart';
import 'package:baravala_baval/app/utils/themes/app_theme.dart';
import 'package:baravala_baval/generated/l10n.dart';

class _CapturingAuthService implements AuthService {
  String? capturedCreds;
  String? capturedPassword;

  @override
  Future<HttpResponse<DistrictListModel>> getDistrictListData() async {
    return HttpResponse(
      DistrictListModel(status: true, message: 'ok', districts: []),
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
    return HttpResponse(
      SubDistrictListModel(status: true, message: 'ok', subDistrict: []),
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
    return HttpResponse(
      VillageListModel(status: true, message: 'ok', village: []),
      dio.Response(
        requestOptions: dio.RequestOptions(path: '/villages'),
        statusCode: 200,
      ),
    );
  }

  @override
  Future<AuthModel> login(String email, String pass) async {
    capturedCreds = email;
    capturedPassword = pass;
    return AuthModel(
      status: false,
      message: 'ok',
      token: '',
      isAdmin: false,
      userId: '',
    );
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

  tearDown(() async {
    await getIt.reset();
    Get.reset();
  });

  testWidgets(
    'SignIn preserves typed credentials after SignUp -> offAllNamed(signIn)',
    (tester) async {
      final service = _CapturingAuthService();
      getIt.registerLazySingleton<AuthController>(() => AuthController(service));

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(400, 812),
          builder: (_, __) => GetMaterialApp(
            theme: SpAppTheme.lightTheme,
            localizationsDelegates: const [S.delegate],
            supportedLocales: S.delegate.supportedLocales,
            initialRoute: AppRoutes.signIn,
            getPages: [
              GetPage(name: AppRoutes.signIn, page: () => SignInScreen()),
              GetPage(name: AppRoutes.signUp, page: () => SignUpScreen()),
            ],
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Navigate SignIn -> SignUp -> offAllNamed(SignIn), reproducing signup completion.
      Get.toNamed(AppRoutes.signUp);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      Get.offAllNamed(AppRoutes.signIn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // Enter credentials on the newly mounted SignInScreen and tap Login.
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'bhuvakrish25@gmail.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'Krish123');
      await tester.pump();

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();

      await tester.ensureVisible(find.text('Login'));
      await tester.tap(find.text('Login'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(service.capturedCreds, 'bhuvakrish25@gmail.com');
      expect(service.capturedPassword, 'Krish123');
    },
  );
}
