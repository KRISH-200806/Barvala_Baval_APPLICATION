import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:baravala_baval/app/controllers/home_controller.dart';
import 'package:baravala_baval/app/data/apis/api_client/api_client.dart';
import 'package:baravala_baval/app/utils/helpers/injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fake HTTP layer: each request waits on a completer the test controls.
class _FakeAdapter implements HttpClientAdapter {
  final List<_PendingRequest> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    final pending = _PendingRequest(options);
    requests.add(pending);
    cancelFuture?.then((_) {
      if (!pending.completer.isCompleted) {
        pending.completer.completeError(
          DioException(
            requestOptions: options,
            type: DioExceptionType.cancel,
          ),
        );
      }
    });
    return pending.completer.future;
  }

  @override
  void close({bool force = false}) {}

  List<_PendingRequest> forPath(String fragment) =>
      requests.where((r) => r.options.uri.path.contains(fragment)).toList();
}

class _PendingRequest {
  _PendingRequest(this.options);
  final RequestOptions options;
  final Completer<ResponseBody> completer = Completer<ResponseBody>();
  bool get isMembersList => options.uri.path.endsWith('/members/');
  Map<String, String> get query => options.uri.queryParameters;

  void reply(Map<String, dynamic> body, {int status = 200}) {
    completer.complete(
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      ),
    );
  }

  void fail() {
    completer.completeError(
      DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      ),
    );
  }
}

Map<String, dynamic> _membersPage(
  List<Object> ids, {
  required int count,
  String? next,
}) => {
  'count': count,
  'next': next,
  'previous': null,
  'results': {
    'status': true,
    'message': 'ok',
    'users_data': [
      for (final id in ids) {'id': id, 'name': 'Member $id'},
    ],
  },
};

Future<void> _settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late _FakeAdapter adapter;
  late HomeController controller;

  setUp(() async {
    dotenv.testLoad(fileInput: 'BASE_URL=https://test.local/api/');
    SharedPreferences.setMockInitialValues({'token': 'test-token'});
    final prefs = await SharedPreferences.getInstance();
    await getIt.reset();
    getIt.registerSingleton<SharedPreferences>(prefs);

    adapter = _FakeAdapter();
    ApiClient.debugSetSharedDio(Dio()..httpClientAdapter = adapter);

    controller = HomeController();
    await _settle();
    // The constructor pre-fetches the profile; answer it so it is not pending.
    for (final r in adapter.forPath('/members/profile/')) {
      r.reply({'status': true, 'message': 'ok'});
    }
    await _settle();
  });

  tearDown(() {
    controller.cancelPendingWork();
    ApiClient.debugSetSharedDio(null);
  });

  List<_PendingRequest> memberRequests() =>
      adapter.requests.where((r) => r.isMembersList).toList();

  test('same query while loading is shared, not sent twice', () async {
    final first = controller.memberApi();
    final second = controller.memberApi();
    await _settle();

    expect(memberRequests(), hasLength(1));

    memberRequests().single.reply(_membersPage([1, 2], count: 2));
    await Future.wait([first, second]);
    expect(controller.allMembers, hasLength(2));
    expect(controller.isLoadingMembers.value, isFalse);
  });

  test('a new query replaces a stuck one instead of being dropped', () async {
    unawaited(controller.memberApi());
    await _settle();
    final stuck = memberRequests().single;

    // Before the fix this call was ignored because the first was "loading".
    final latest = controller.memberApi(villageId: 'Surat');
    await _settle();

    expect(memberRequests(), hasLength(2));
    expect(stuck.completer.isCompleted, isTrue, reason: 'old request cancelled');
    expect(memberRequests().last.query['village'], 'Surat');

    memberRequests().last.reply(_membersPage(['7'], count: 1));
    await latest;
    expect(controller.allMembers.map((m) => m.id), ['7']);
    expect(controller.isLoadingMembers.value, isFalse);
  });

  test('a late response for an old query is ignored', () async {
    unawaited(controller.memberApi(villageId: 'A'));
    await _settle();
    final old = memberRequests().single;

    final latest = controller.memberApi(villageId: 'B');
    await _settle();
    memberRequests().last.reply(_membersPage(['20'], count: 1));
    await latest;

    // Even if the server still answers the cancelled call, nothing changes.
    if (!old.completer.isCompleted) {
      old.reply(_membersPage(['10'], count: 1));
    }
    await _settle();
    expect(controller.allMembers.map((m) => m.id), ['20']);
  });

  test('next page uses page 1 query and keeps paging after a failure', () async {
    final first = controller.memberApi(villageId: 'Surat');
    await _settle();
    memberRequests().single.reply(
      _membersPage(List.generate(10, (i) => i + 1), count: 25, next: 'p2'),
    );
    await first;
    expect(controller.hasMoreMembers.value, isTrue);

    // Screen passes a different search text; page 2 must still match page 1.
    unawaited(controller.loadMoreMembers(villageId: null, searchQuery: 'xyz'));
    await _settle();
    final page2 = memberRequests().last;
    expect(page2.query['page'], '2');
    expect(page2.query['village'], 'Surat');
    expect(page2.query.containsKey('name'), isFalse);

    page2.fail();
    await _settle();
    expect(controller.hasMoreMembers.value, isTrue, reason: 'a blip must not end paging');
    expect(controller.currentMemberPage.value, 1);
    expect(controller.isLoadingMoreMembers.value, isFalse);
  });

  test('search text is URL-encoded', () async {
    unawaited(controller.memberApi(searchQuery: 'A & B'));
    await _settle();
    expect(memberRequests().single.query['name'], 'A & B');
  });

  test('no request is sent after logout (no token)', () async {
    await getIt<SharedPreferences>().remove('token');
    await controller.memberApi();
    await controller.businessViewApi();
    await _settle();
    expect(memberRequests(), isEmpty);
    expect(adapter.forPath('/business/'), isEmpty);
  });

  test(
    'member business filter sends category/sub_category/business params, paginates page 2, and reset restores unfiltered list',
    () async {
      final initial = controller.memberApi();
      await _settle();
      memberRequests().single.reply(_membersPage(['m1', 'm2', 'm3'], count: 3));
      await initial;

      controller.applyMemberBusinessFilter(
        categoryId: 'cat-1',
        subCategoryId: 'sub-2',
      );
      await _settle();

      final req = memberRequests().last;
      expect(req.query['business'], 'sub-2');
      expect(req.query['category'], 'cat-1');
      expect(req.query['sub_category'], 'sub-2');

      req.reply(
        _membersPage(
          List.generate(10, (i) => 'm${i + 1}'),
          count: 15,
          next: 'p2',
        ),
      );
      await _settle();

      expect(controller.activeMemberFilterCount, 2);
      expect(controller.hasMoreMembers.value, isTrue);
      expect(adapter.forPath('/business/'), isEmpty);

      // Page 2 must preserve business/category/sub_category params
      unawaited(controller.loadMoreMembers());
      await _settle();
      final page2 = memberRequests().last;
      expect(page2.query['page'], '2');
      expect(page2.query['business'], 'sub-2');
      expect(page2.query['category'], 'cat-1');
      expect(page2.query['sub_category'], 'sub-2');
      page2.reply(_membersPage(['m11', 'm12'], count: 12));
      await _settle();
      expect(controller.filteredMembers, hasLength(12));

      // Reset clears filter and fetches unfiltered members
      controller.resetMemberFilters();
      await _settle();
      expect(controller.activeMemberFilterCount, 0);
      final resetReq = memberRequests().last;
      expect(resetReq.query.containsKey('business'), isFalse);
      expect(resetReq.query.containsKey('category'), isFalse);
      expect(resetReq.query.containsKey('sub_category'), isFalse);
      resetReq.reply(_membersPage(['m1', 'm2', 'm3'], count: 3));
      await _settle();
      expect(controller.filteredMembers, hasLength(3));
    },
  );
}
