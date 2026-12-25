import 'package:sabhaya_parivar/app/utils/helpers/injectable_properties/injectable_properties.dart';
import 'package:sabhaya_parivar/app/utils/helpers/injectable/injectable.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

final cacheOption = CacheOptions(
  store: kIsWeb
      ? MemCacheStore()
      : HiveCacheStore(getIt<AppDirectory>().temporaryDirectory.path),
  hitCacheOnErrorExcept: [401, 403],
  maxStale: const Duration(days: 7),
  // POST must never be cached: the cache key is the URL only, so a cached
  // login/register response could be replayed for a different user.
  allowPostMethod: false,
);
