import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:dio_offline_sync/dio_offline_sync.dart';
import 'package:dio_offline_sync/src/interceptor/offline_interceptor.dart';

class MockOfflineStorage implements OfflineStorage {
  final List<OfflineRequest> _requests = [];

  @override
  Future<void> save(OfflineRequest request) async {
    _requests.add(request);
  }

  @override
  Future<List<OfflineRequest>> getAll() async {
    return List.from(_requests);
  }

  @override
  Future<void> delete(String id) async {
    _requests.removeWhere((r) => r.id == id);
  }

  @override
  Future<void> clear() async {
    _requests.clear();
  }
}

class MockNetworkChecker implements NetworkChecker {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onConnectivityChanged => Stream.value(true);
}

void main() {
  test('addOfflineSupport adds OfflineInterceptor', () {
    final dio = Dio();
    final storage = MockOfflineStorage();
    final networkChecker = MockNetworkChecker();

    dio.addOfflineSupport(storage: storage, networkChecker: networkChecker);

    expect(dio.interceptors.any((i) => i is OfflineInterceptor), isTrue);
  });
}
