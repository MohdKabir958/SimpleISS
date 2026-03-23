import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'reports_api.dart';

part 'reports_provider.g.dart';

@riverpod
Future<Map<String, dynamic>> dailyState(Ref ref) async {
  return ref.watch(reportsApiProvider).getStats();
}

@riverpod
Future<Map<String, dynamic>> monthlyState(Ref ref) async {
  return ref.watch(reportsApiProvider).getRevenue();
}

@riverpod
Future<List<dynamic>> popularItems(Ref ref) async {
  return ref.watch(reportsApiProvider).getPopularItems();
}
