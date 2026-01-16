import 'package:dio/dio.dart';
import 'package:dio_offline_sync/offline_sync.dart';
import 'package:hive/hive.dart';

void main() async {
  // Ensure Hive is initialized (Path required for non-Flutter pure Dart)
  // For Flutter, utilize Hive.initFlutter()
  Hive.init('.');

  final dio = Dio(BaseOptions(baseUrl: 'https://jsonplaceholder.typicode.com'));

  // ONE LINE SETUP
  dio.addOfflineSupport(
    storage: HiveOfflineStorage(),
    syncStrategy: SyncStrategy.auto,
    retryPolicy: RetryPolicy.exponential(maxRetries: 4),
  );

  print('Sending Request...');
  try {
    final response = await dio.post(
      '/posts',
      data: {'title': 'foo', 'body': 'bar', 'userId': 1},
    );

    if (response.statusCode == 202) {
      print('⚠️ Device is offline. Request queued!');
    } else {
      print('✅ Success: ${response.data}');
    }
  } catch (e) {
    print('Error: $e');
  }
}
