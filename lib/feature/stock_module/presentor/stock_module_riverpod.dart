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

  Future<void> goToScanerPage() async {
    final code = await Head.to(AppPages.qrScanner);
    if (code != null) {
      await _postBoxCode(code.toString());
    } else if (code != null) {
      showCustomSnackBar(message: "No QR code detected. Please try again.");
    }
  }

  Future<void> getAllRaisedIssue() async {
    final issueResult = await repository.getAllRaisedIssue();
    issueResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load raised issues.',
        );
      },
      (data) {
        state = state.copyWith(raisedIssue: data);
      },
    );
  }

  Future<void> _postBoxCode(String code) async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final issueResult = await repository.postBoxScanning(code);
      await issueResult.fold(
        (failure) {
          showCustomSnackBar(
            message: failure.message ?? 'Failed to upload box code.',
          );
        },
        (_) async {
          await refreshIssue();
        },
      );
    } else {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
  }

  Future<void> refreshIssue() async {
    state = state.copyWith(refreshing: true);
    await getAllRaisedIssue();
    state = state.copyWith(refreshing: false);
  }
}

final stockModuleProvider =
    StateNotifierProvider<StockModuleStateNotifier, StockModuleState>(
      (ref) => sl<StockModuleStateNotifier>(),
    );

final getRaisedIssueProvider = FutureProvider(
  (ref) => ref.read(stockModuleProvider.notifier).getAllRaisedIssue(),
);
