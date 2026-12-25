import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabhaya_parivar/app/data/apis/interceptors/language_interceptor.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';

abstract class DefaultPath {
  Directory getTemporaryDirectory();

  Directory getDocumentDirectory();
}

@lazySingleton
class AppDirectory implements DefaultPath {
  AppDirectory({
    @Named('temporary') required this.temporaryDirectory,
    @Named('document') required this.documentDirectory,
  });
  final Directory temporaryDirectory;
  final Directory documentDirectory;

  @override
  Directory getTemporaryDirectory() => temporaryDirectory;

  @override
  Directory getDocumentDirectory() => documentDirectory;
}

@module
abstract class RegisterModule {
  @singleton
  Dio dio() {
    final dioInstance = Dio(
      BaseOptions(
        baseUrl: ApiEndPoint.baseUrl,
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        connectTimeout: const Duration(seconds: 15),
        headers: {
          'versioncode': '1',
          'devicetype': kIsWeb
              ? 'Web'
              : switch (defaultTargetPlatform) {
                  TargetPlatform.android => 'Android',
                  TargetPlatform.iOS => 'iOS',
                  _ => 'Other',
                },
        },
      ),
    );

    // Add language interceptor for Retrofit services
    dioInstance.interceptors.add(LanguageInterceptor());

    return dioInstance;
  }

  @preResolve
  Future<SharedPreferences> pref() => SharedPreferences.getInstance();

  @preResolve
  @Named('temporary')
  Future<Directory> temporaryDirectory() async {
    if (kIsWeb) return Directory('');
    return getTemporaryDirectory();
  }

  @preResolve
  @Named('document')
  Future<Directory> documentDirectory() async {
    if (kIsWeb) return Directory('');
    return getApplicationDocumentsDirectory();
  }
}
