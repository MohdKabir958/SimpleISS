import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../super_admin_api.dart';

part 'super_admin_provider.g.dart';

@riverpod
Future<Map<String, dynamic>> superAdminStats(Ref ref) async {
  return ref.watch(superAdminApiProvider).getStats();
}

@riverpod
Future<List<dynamic>> allRestaurants(Ref ref) async {
  return ref.watch(superAdminApiProvider).getRestaurants();
}
@riverpod
Future<List<dynamic>> allUsers(Ref ref) async {
  return ref.watch(superAdminApiProvider).getUsers();
}
