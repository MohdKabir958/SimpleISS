import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'table_management_api.dart';
import '../dashboard/dashboard_provider.dart';
import '../../../shared/models/table_model.dart';

part 'table_management_provider.g.dart';

@riverpod
class AdminTables extends _$AdminTables {
  @override
  FutureOr<List<TableModel>> build() async {
    return ref.watch(tableManagementApiProvider).getTables();
  }

  Future<List<TableModel>> _getTables() async {
    return ref.read(tableManagementApiProvider).getTables();
  }

  Future<void> addTable(int number, int capacity) async {
    final previous = state is AsyncData<List<TableModel>>
        ? (state as AsyncData<List<TableModel>>).value
        : null;
    state = const AsyncLoading();
    try {
      await ref.read(tableManagementApiProvider).createTable(number, capacity);
      ref.invalidate(dashboardStatsProvider);
      state = AsyncData(await _getTables());
    } catch (e, st) {
      // Keep the existing list on failures (e.g. 409 table-number conflict)
      if (previous != null) {
        state = AsyncData(previous);
      } else {
        state = AsyncError(e, st);
      }
      rethrow;
    }
  }

  Future<void> updateTable(String id, {int? tableNumber, int? capacity, bool? isActive}) async {
    final previous = state is AsyncData<List<TableModel>>
        ? (state as AsyncData<List<TableModel>>).value
        : null;
    state = const AsyncLoading();
    try {
      await ref
          .read(tableManagementApiProvider)
          .updateTable(id, tableNumber: tableNumber, capacity: capacity, isActive: isActive);
      ref.invalidate(dashboardStatsProvider);
      state = AsyncData(await _getTables());
    } catch (e, st) {
      if (previous != null) {
        state = AsyncData(previous);
      } else {
        state = AsyncError(e, st);
      }
      rethrow;
    }
  }

  Future<void> toggleStatus(String id, bool isActive) async {
    final previous = state is AsyncData<List<TableModel>>
        ? (state as AsyncData<List<TableModel>>).value
        : null;
    state = const AsyncLoading();
    try {
      await ref.read(tableManagementApiProvider).toggleTableStatus(id, isActive);
      ref.invalidate(dashboardStatsProvider);
      state = AsyncData(await _getTables());
    } catch (e, st) {
      if (previous != null) {
        state = AsyncData(previous);
      } else {
        state = AsyncError(e, st);
      }
      rethrow;
    }
  }

  Future<void> deleteTable(String id) async {
    final previous = state is AsyncData<List<TableModel>>
        ? (state as AsyncData<List<TableModel>>).value
        : null;
    state = const AsyncLoading();
    try {
      await ref.read(tableManagementApiProvider).deleteTable(id);
      ref.invalidate(dashboardStatsProvider);
      state = AsyncData(await _getTables());
    } catch (e, st) {
      if (previous != null) {
        state = AsyncData(previous);
      } else {
        state = AsyncError(e, st);
      }
      rethrow;
    }
  }
}
