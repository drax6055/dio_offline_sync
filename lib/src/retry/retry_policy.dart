class RetryPolicy {
  final int maxRetries;
  final Duration baseDelay;

  const RetryPolicy({
    this.maxRetries = 3,
    this.baseDelay = const Duration(seconds: 2),
  });

  factory RetryPolicy.exponential({
    int maxRetries = 3,
    Duration baseDelay = const Duration(seconds: 2),
  }) {
    return RetryPolicy(maxRetries: maxRetries, baseDelay: baseDelay);
  }

  factory RetryPolicy.noRetry() {
    return const RetryPolicy(maxRetries: 0);
  }

  bool shouldRetry(int currentRetryCount) {
    return currentRetryCount < maxRetries;
  }

  Duration getDelay(int currentRetryCount) {
    // Exponential backoff: base * 2^currentRetryCount
    // Example: base=2s
    // Retry 0: 2s * 1 = 2s
    // Retry 1: 2s * 2 = 4s
    // Retry 2: 2s * 4 = 8s
    return baseDelay * (1 << currentRetryCount);
  }
}
