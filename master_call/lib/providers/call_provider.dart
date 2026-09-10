import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/zego_call_service.dart';

final zegoCallServiceProvider = Provider<ZegoCallService>((ref) {
  return ZegoCallService.instance;
});
