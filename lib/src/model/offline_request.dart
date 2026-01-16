import 'dart:convert';
import 'package:equatable/equatable.dart';

/// Represents a stored offline request that needs to be synced later.
class OfflineRequest extends Equatable {
  final String id;
  final String method;
  final String url;
  final Map<String, dynamic>? headers;
  final dynamic body;
  final String? contentType;
  final int timestamp;
  final int retryCount;

  const OfflineRequest({
    required this.id,
    required this.method,
    required this.url,
    this.headers,
    this.body,
    this.contentType,
    required this.timestamp,
    this.retryCount = 0,
  });

  OfflineRequest copyWith({
    String? id,
    String? method,
    String? url,
    Map<String, dynamic>? headers,
    dynamic body,
    String? contentType,
    int? timestamp,
    int? retryCount,
  }) {
    return OfflineRequest(
      id: id ?? this.id,
      method: method ?? this.method,
      url: url ?? this.url,
      headers: headers ?? this.headers,
      body: body ?? this.body,
      contentType: contentType ?? this.contentType,
      timestamp: timestamp ?? this.timestamp,
      retryCount: retryCount ?? this.retryCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'method': method,
      'url': url,
      'headers': headers,
      'body': body, // Assumes body is already JSON compatible or primitive
      'contentType': contentType,
      'timestamp': timestamp,
      'retryCount': retryCount,
    };
  }

  factory OfflineRequest.fromJson(Map<String, dynamic> json) {
    return OfflineRequest(
      id: json['id'] as String,
      method: json['method'] as String,
      url: json['url'] as String,
      headers: json['headers'] != null 
          ? Map<String, dynamic>.from(json['headers'] as Map) 
          : null,
      body: json['body'],
      contentType: json['contentType'] as String?,
      timestamp: json['timestamp'] as int,
      retryCount: json['retryCount'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        id,
        method,
        url,
        headers,
        body,
        contentType,
        timestamp,
        retryCount,
      ];
}
