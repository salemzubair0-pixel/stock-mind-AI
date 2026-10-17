/// The upload and processing state of the file import workflow
enum ImportUploadState {
  /// Initial idle state where user can drag & drop or pick a file
  idle,

  /// File is picked locally, pre-checks displayed, ready for upload
  fileSelected,

  /// File is uploading in progress with percentage and speed indicators
  uploading,

  /// Upload succeeded (100% verified, SHA-256 integrity confirmed)
  success,

  /// Upload failed or timed out (ERR_UPLOAD_TIMEOUT with troubleshooting)
  error,
}
