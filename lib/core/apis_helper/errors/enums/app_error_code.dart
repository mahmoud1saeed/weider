enum AppErrorCode {
  // Network
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  validation,
  server,
  cancelled,

  // Local
  fileNotFound,
  fileAccessDenied,
  invalidFile,
  storage,

  // Parsing
  invalidFormat,

  unknown,
}
