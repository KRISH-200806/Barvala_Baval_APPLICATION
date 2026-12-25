import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabhaya_parivar/app/controllers/setting_controller.dart';
import 'package:sabhaya_parivar/app/data/apis/api_client/api_client.dart';
import 'package:sabhaya_parivar/app/utils/helpers/injectable/injectable.dart';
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
          DioException(requestOptions: options, type: DioExceptionType.cancel),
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

Map<String, dynamic> _pendingUsers(List<String> ids) => {
  'status': true,
  'message': 'ok',
  'pending_count': ids.length,
  'users': [
    for (final id in ids)
      {'id': id, 'name': 'User $id', 'email': '', 'mobile_number': ''},
  ],
};

Map<String, dynamic> _pendingBusinesses(List<String> ids) => {
  'status': true,
  'message': 'ok',
  'pending_count': ids.length,
  'pending_businesses': [
    for (final id in ids) {'business_id': id, 'business_name': 'Biz $id'},
  ],
};

Future<void> _settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// Snackbars need a running app; in a unit test they throw. Only the list
/// state matters here, so those errors are ignored.
Future<void> _quiet(Future<void> f) => f.catchError((Object _) {});

void main() {
  late _FakeAdapter adapter;
  late SettingController controller;

  setUp(() async {
    dotenv.testLoad(fileInput: 'BASE_URL=https://test.local/api/');
    SharedPreferences.setMockInitialValues({'token': 'test-token'});
    final prefs = await SharedPreferences.getInstance();
    await getIt.reset();
    getIt.registerSingleton<SharedPreferences>(prefs);
    adapter = _FakeAdapter();
    ApiClient.debugSetSharedDio(Dio()..httpClientAdapter = adapter);
    controller = SettingController();

    final load = controller.fetchPendingUsers();
    await _settle();
    adapter.forPath('pending-approvals').single.reply(_pendingUsers(['1', '2', '3']));
    await load;
  });

  tearDown(() => ApiClient.debugSetSharedDio(null));

  test('approve removes the row at once, before the server answers', () async {
    final approve = _quiet(controller.approveUser('2'));
    await _settle();

    expect(controller.pendingUsers.map((u) => u.id), ['1', '3']);
    expect(controller.pendingCount.value, 2);

    adapter.forPath('members/approve').single.reply({
      'status': true,
      'message': 'Approved',
    });
    await approve;
    expect(controller.pendingUsers.map((u) => u.id), ['1', '3']);
    expect(controller.isUserBusy('2'), isFalse);
  });

  test('a failed approve puts the row back in the same place', () async {
    final approve = _quiet(controller.approveUser('2'));
    await _settle();
    adapter.forPath('members/approve').single.fail();
    await approve;

    expect(controller.pendingUsers.map((u) => u.id), ['1', '2', '3']);
    expect(controller.pendingCount.value, 3);
    expect(controller.isUserBusy('2'), isFalse);
  });

  test('server "status: false" also puts the row back', () async {
    final decline = _quiet(controller.declineUser('1', 'wrong village'));
    await _settle();
    expect(controller.pendingUsers.map((u) => u.id), ['2', '3']);
    adapter.forPath('members/approve').single.reply({
      'status': false,
      'message': 'Not allowed',
    });
    await decline;
    expect(controller.pendingUsers.map((u) => u.id), ['1', '2', '3']);
  });

  test(
    'a refetch does not bring back a row that is in flight or done',
    () async {
      final approve = _quiet(controller.approveUser('2'));
      await _settle();

      // Admin leaves and opens the screen again while approve is still running.
      final refetch = controller.fetchPendingUsers(force: true);
      await _settle();
      adapter.forPath('pending-approvals').last.reply(_pendingUsers(['1', '2', '3']));
      await refetch;
      expect(controller.pendingUsers.map((u) => u.id), ['1', '3']);
      expect(controller.pendingCount.value, 2);

      // A fetch that started before the approve finished, but answers after.
      final slowFetch = controller.fetchPendingUsers(force: true);
      await _settle();
      adapter.forPath('members/approve').single.reply({
        'status': true,
        'message': 'ok',
      });
      await approve;
      adapter.forPath('pending-approvals').last.reply(_pendingUsers(['1', '2', '3']));
      await slowFetch;
      expect(controller.pendingUsers.map((u) => u.id), ['1', '3']);

      // A fetch that starts after the approve is trusted as-is.
      final fresh = controller.fetchPendingUsers(force: true);
      await _settle();
      adapter.forPath('pending-approvals').last.reply(_pendingUsers(['1', '3']));
      await fresh;
      expect(controller.pendingUsers.map((u) => u.id), ['1', '3']);
    },
  );

  test('two rows can be approved in parallel', () async {
    final a = _quiet(controller.approveUser('1'));
    final b = _quiet(controller.approveUser('3'));
    await _settle();
    expect(controller.pendingUsers.map((u) => u.id), ['2']);

    final calls = adapter.forPath('members/approve');
    expect(calls, hasLength(2));
    calls[1].reply({'status': true, 'message': 'ok'});
    calls[0].fail();
    await Future.wait([a, b]);
    expect(controller.pendingUsers.map((u) => u.id), ['1', '2']);
  });

  test('business approve removes at once and restores on failure', () async {
    final load = controller.fetchPendingBusinesses();
    await _settle();
    adapter.forPath('pending-list').single.reply(_pendingBusinesses(['10', '20']));
    await load;
    expect(controller.pendingBusinesses.map((b) => b.businessId), ['10', '20']);

    final ok = _quiet(controller.approveBusiness('10'));
    final bad = _quiet(controller.declineBusiness('20', 'spam'));
    await _settle();
    expect(controller.pendingBusinesses, isEmpty);
    expect(controller.pendingBusinessCount.value, 0);

    final calls = adapter.forPath('approve-decline');
    calls[0].reply({'status': true, 'message': 'ok'});
    calls[1].fail();
    await Future.wait([ok, bad]);
    expect(controller.pendingBusinesses.map((b) => b.businessId), ['20']);
    expect(controller.pendingBusinessCount.value, 1);
  });
}
