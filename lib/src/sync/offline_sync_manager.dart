import 'dart:async';
import 'package:dio/dio.dart';
import '../storage/offline_storage.dart';
import '../retry/retry_policy.dart';
import '../utils/network_checker.dart';
import '../model/offline_request.dart';

enum SyncStrategy { auto, manual }

class OfflineSyncManager {
  final Dio dio;
  final OfflineStorage storage;
  final RetryPolicy retryPolicy;
  final NetworkChecker networkChecker;
  final SyncStrategy syncStrategy;

  bool _isSyncing = false;
  StreamSubscription? _networkSubscription;

  OfflineSyncManager({
    required this.dio,
    required this.storage,
    required this.retryPolicy,
    required this.networkChecker,
    this.syncStrategy = SyncStrategy.auto,
  }) {
    if (syncStrategy == SyncStrategy.auto) {
      startListening();
    }
  }

  void startListening() {
    stopListening();
    _networkSubscription = networkChecker.onConnectivityChanged.listen((
      isConnected,
    ) {
      if (isConnected) {
        triggerSync();
      }
    });
  }

  void stopListening() {
    _networkSubscription?.cancel();
    _networkSubscription = null;
  }

  Future<void> triggerSync() async {
    if (_isSyncing) return;

    // Check network again before starting
    if (!await networkChecker.isConnected) return;

    _isSyncing = true;
    try {
      final requests = await storage.getAll();

      for (final request in requests) {
        // If connection dropped during sync, stop.
        if (!await networkChecker.isConnected) break;

        final result = await _replayRequest(request);

        if (result == _ReplayResult.success) {
          // Continue to next
        } else if (result == _ReplayResult.failedRetriable) {
          // Schedule retry and stop syncing for now (FIFO preservation)
          final delay = retryPolicy.getDelay(request.retryCount + 1);
          Timer(delay, triggerSync);
          break;
        } else if (result == _ReplayResult.failedSkipped) {
          // Skipped (deleted), continue to next
        }
      }
    } finally {
      // Small delay to release lock
      _isSyncing = false;
    }
  }

  Future<_ReplayResult> _replayRequest(OfflineRequest request) async {
    try {
      await dio.request(
        request.url,
        data: request.body,
        options: Options(
          method: request.method,
          headers: request.headers,
          contentType: request.contentType,
          // Prevent Interceptor from re-queuing this request
          extra: {'offline_sync_retry': true},
        ),
      );

      // Success
      await storage.delete(request.id);
      return _ReplayResult.success;
    } catch (e) {
      // Determine if we should retry
      final newCount = request.retryCount + 1;

      if (retryPolicy.shouldRetry(newCount)) {
        final updated = request.copyWith(retryCount: newCount);
        await storage.save(updated);
        return _ReplayResult.failedRetriable;
      } else {
        // Exceeded retries, delete and skip
        await storage.delete(request.id);
        return _ReplayResult.failedSkipped;
      }
    }
  }
}

enum _ReplayResult { success, failedRetriable, failedSkipped }
