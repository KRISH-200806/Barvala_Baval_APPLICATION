// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:io' as _i497;

import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:sabhaya_parivar/app/controllers/app_controller.dart' as _i593;
import 'package:sabhaya_parivar/app/controllers/auth_controller.dart' as _i34;
import 'package:sabhaya_parivar/app/controllers/business_controller.dart'
    as _i530;
import 'package:sabhaya_parivar/app/controllers/home_controller.dart' as _i772;
import 'package:sabhaya_parivar/app/controllers/setting_controller.dart'
    as _i167;
import 'package:sabhaya_parivar/app/data/services/authService/auth_service.dart'
    as _i915;
import 'package:sabhaya_parivar/app/data/services/common/socket_service.dart'
    as _i73;
import 'package:sabhaya_parivar/app/utils/helpers/injectable_properties/injectable_properties.dart'
    as _i438;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.pref(),
      preResolve: true,
    );
    gh.singleton<_i361.Dio>(() => registerModule.dio());
    gh.lazySingleton<_i593.AppController>(() => _i593.AppController());
    gh.lazySingleton<_i530.BusinessController>(
      () => _i530.BusinessController(),
    );
    gh.lazySingleton<_i772.HomeController>(() => _i772.HomeController());
    gh.lazySingleton<_i167.SettingController>(() => _i167.SettingController());
    gh.lazySingleton<_i73.SocketService>(() => _i73.SocketService());
    gh.lazySingleton<_i915.AuthService>(
      () => _i915.AuthService(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i915.RefreshTokenService>(
      () => _i915.RefreshTokenService(gh<_i361.Dio>()),
    );
    await gh.factoryAsync<_i497.Directory>(
      () => registerModule.temporaryDirectory(),
      instanceName: 'temporary',
      preResolve: true,
    );
    await gh.factoryAsync<_i497.Directory>(
      () => registerModule.documentDirectory(),
      instanceName: 'document',
      preResolve: true,
    );
    gh.lazySingleton<_i438.AppDirectory>(
      () => _i438.AppDirectory(
        temporaryDirectory: gh<_i497.Directory>(instanceName: 'temporary'),
        documentDirectory: gh<_i497.Directory>(instanceName: 'document'),
      ),
    );
    gh.lazySingleton<_i34.AuthController>(
      () => _i34.AuthController(gh<_i915.AuthService>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i438.RegisterModule {}
