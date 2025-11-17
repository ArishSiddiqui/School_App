import 'package:can_image/core/const/app_const.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/networkChecker/network_checker.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import '../../../config/navigation/navigator.dart';
import 'stock_module_repository.dart';
import 'stock_module_state.dart';

class StockModuleStateNotifier extends StateNotifier<StockModuleState> {
  final StockModuleRepository repository;
  StockModuleStateNotifier({required this.repository})
    : super(const StockModuleState());

  Future<void> goToScanerPage({required String id}) async {
    final code = await Head.to(AppPages.qrScanner);
    if (code != null) {
      await _postBoxCode(code: code.toString(), id: id);
    } else if (code != null) {
      showCustomSnackBar(message: "No QR code detected. Please try again.");
    }
  }

  void showPickedUpMessage() {
    showCustomSnackBar(
      message: "This box is already picked. You can’t select it again.",
    );
  }

  Future<void> getAllInventory() async {
    final issueResult = await repository.getAllInvetory();
    issueResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load all inventories.',
        );
      },
      (data) {
        final List<Map<String, dynamic>> allInventory =
            List<Map<String, dynamic>>.from(data["data"]);
        state = state.copyWith(allInvetory: allInventory);
      },
    );
  }

  Future<void> getInventoryDetail({required String id}) async {
    final issueResult = await repository.getInvetoryDetail(id: id);
    issueResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load inventory detail.',
        );
      },
      (data) {
        final List<Map<String, dynamic>> inventoryDetail =
            List<Map<String, dynamic>>.from(data["data"]);
        state = state.copyWith(inventoryDetail: inventoryDetail);
      },
    );
  }

  Future<void> _postBoxCode({required String code, required String id}) async {
    state = state.copyWith(status: ApiStatus.loading);
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final issueResult = await repository.postBoxScanning(code: code, id: id);
      await issueResult.fold(
        (failure) {
          showCustomSnackBar(
            message: failure.message ?? 'Failed to upload box code.',
          );
        },
        (_) async {
          await refreshStock();
          await refreshStockDetail(id);
        },
      );
    } else {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
    state = state.copyWith(status: ApiStatus.initial);
  }

  Future<void> refreshStock() async {
    state = state.copyWith(refreshing: true);
    await getAllInventory();
    state = state.copyWith(refreshing: false);
  }

  Future<void> refreshStockDetail(String id) async {
    state = state.copyWith(refreshing: true);
    await getInventoryDetail(id: id);
    state = state.copyWith(refreshing: false);
  }
}

final stockModuleProvider =
    StateNotifierProvider<StockModuleStateNotifier, StockModuleState>(
      (ref) => sl<StockModuleStateNotifier>(),
    );

final getAllInventoryProvider = FutureProvider(
  (ref) => ref.read(stockModuleProvider.notifier).getAllInventory(),
);

final getInventoryDetailProvider = FutureProvider.family<void, String>(
  (ref, id) =>
      ref.read(stockModuleProvider.notifier).getInventoryDetail(id: id),
);
