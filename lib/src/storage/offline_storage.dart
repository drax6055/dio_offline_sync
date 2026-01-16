import '../model/offline_request.dart';

/// Abstract interface for storing offline requests.
abstract class OfflineStorage {
  /// Save a request to storage.
  Future<void> save(OfflineRequest request);

  /// Retrieve all stored requests, ideally sorted by timestamp (oldest first).
  Future<List<OfflineRequest>> getAll();

  /// Delete a specific request by ID.
  Future<void> delete(String id);

  /// Clear all stored requests.
  Future<void> clear();
}
