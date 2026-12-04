import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/core_providers.dart';
import '../../../core/utils/json.dart';
import 'dashboard.dart';

final dashboardProvider = FutureProvider.autoDispose<Dashboard>((ref) async {
  final r = await ref.watch(apiClientProvider).get('/dashboard');
  return Dashboard.fromJson(asJson(r.data), fromCache: r.fromCache);
});
