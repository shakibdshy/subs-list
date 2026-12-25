class StorageUnavailableException implements Exception {
  const StorageUnavailableException([
    this.message = 'Persistent browser storage is unavailable.',
  ]);

  final String message;

  @override
  String toString() => message;
}
