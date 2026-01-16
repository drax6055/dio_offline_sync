import 'package:hive/hive.dart';
import 'offline_storage.dart';
import '../model/offline_request.dart';

/// Default implementation of [OfflineStorage] using Hive.
///
/// Ensure [Hive.init] or [Hive.initFlutter] is called before using this.
class HiveOfflineStorage implements OfflineStorage {
  static const String _boxName = 'dio_offline_sync_requests';

  Box? _box;

  Future<Box> get _getBox async {
    if (_box != null && _box!.isOpen) return _box!;
    _box = await Hive.openBox(_boxName);
    return _box!;
  }

  @override
  Future<void> save(OfflineRequest request) async {
    final box = await _getBox;
    await box.put(request.id, request.toJson());
  }

  @override
  Future<List<OfflineRequest>> getAll() async {
    final box = await _getBox;
    // Robust casting to ensure we handle Map<dynamic, dynamic> from Hive
    final requests = box.values
        .map((e) {
          if (e is Map) {
            try {
              return OfflineRequest.fromJson(Map<String, dynamic>.from(e));
            } catch (_) {
              return null;
            }
          }
          return null;
        })
        .whereType<OfflineRequest>()
        .toList();

    // Sort by timestamp to ensure FIFO execution
    requests.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return requests;
  }

  @override
  Future<void> delete(String id) async {
    final box = await _getBox;
    await box.delete(id);
  }

  @override
  Future<void> clear() async {
    final box = await _getBox;
    await box.clear();
  }
}
