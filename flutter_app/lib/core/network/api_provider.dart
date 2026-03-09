import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_client.dart';
import '../config/api_config.dart';
import '../auth/auth_provider.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final auth = ref.watch(authServiceProvider);
  return ApiClient(
    baseUrl: ApiConfig.baseUrl,
    getAuthToken: () => auth.getIdToken(),
  );
});
