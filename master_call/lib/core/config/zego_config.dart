class ZegoConfig {
  const ZegoConfig._();

  static const int appId = 358293566;

  // Paste the AppSign from the ZEGOCLOUD console here before testing calls.
  static const String appSign = 'ba6cf51cd2db49d1abfff272a68b3d0f2aa604a69f966ac4b9bd964ac42c6b8d';

  static bool get isConfigured =>
      appSign.isNotEmpty && !appSign.contains('PASTE_YOUR');
}
