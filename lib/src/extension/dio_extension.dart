import 'package:dio/dio.dart';
import '../storage/offline_storage.dart';
import '../sync/offline_sync_manager.dart';
import '../retry/retry_policy.dart';
import '../interceptor/offline_interceptor.dart';
import '../utils/network_checker.dart';

extension OfflineDioExtension on Dio {
  /// Enables offline support for this Dio instance.
  ///
  /// [storage] implementation for persisting requests (e.g. HiveOfflineStorage).
  /// [syncStrategy] determines when to replay requests (default: SyncStrategy.auto).
  /// [retryPolicy] configuration for retrying failed sync attempts.
  void addOfflineSupport({
    required OfflineStorage storage,
    SyncStrategy syncStrategy = SyncStrategy.auto,
    RetryPolicy? retryPolicy,
    NetworkChecker? networkChecker,
  }) {
    // Prevent duplicate initialization
    if (interceptors.any((element) => element is OfflineInterceptor)) {
      return;
    }

    final policy = retryPolicy ?? RetryPolicy.exponential();
    final checker = networkChecker ?? NetworkChecker();

    final interceptor = OfflineInterceptor(
      storage: storage,
      networkChecker: checker,
    );

    // Initialize Sync Manager
    // usage of 'this' refers to the Dio instance
    // The manager keeps itself alive via stream listeners.
    OfflineSyncManager(
      dio: this,
      storage: storage,
      retryPolicy: policy,
      networkChecker: checker,
      syncStrategy: syncStrategy,
    );

    // Add interceptor to Dio
    interceptors.add(interceptor);
  }
}
