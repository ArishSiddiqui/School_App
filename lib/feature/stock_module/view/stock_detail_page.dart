import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/const/app_const.dart';
import '../../../core/const/color_const.dart';
import '../../../core/custom/custom.dart';
import '../presentor/stock_module_riverpod.dart';
import 'widgets/widgets.dart';

class StockDetailPage extends ConsumerWidget {
  final String id;
  const StockDetailPage({required this.id, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(stockModuleProvider);
    final notifier = ref.read(stockModuleProvider.notifier);
    final getIssues = ref.watch(getInventoryDetailProvider(id));
    return Scaffold(
      appBar: const CustomAppBar(
        showBackButton: true,
        title: "Inventory Detail",
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: lightIndigoGradient),
        child: SafeArea(
          child: getIssues.when(
            data: (_) {
              return state.refreshing || state.status == ApiStatus.loading
                  ? const CustomLoader()
                  : RefreshIndicator(
                      onRefresh: () async =>
                          ref.invalidate(getInventoryDetailProvider(id)),
                      child: state.inventoryDetail.isEmpty
                          ? NoRecordFound(
                              onRefresh: () => notifier.refreshStockDetail(id),
                            )
                          : SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  DataTable(
                                    columns: const [
                                      DataColumn(label: HeadingText('Scan')),
                                    ],
                                    rows: List.generate(
                                      state.inventoryDetail.length,
                                      (index) {
                                        final data =
                                            state.inventoryDetail[index];
                                        final bool isAccepted =
                                            data["isAccepted"] ?? false;
                                        return DataRow(
                                          cells: [
                                            DataCell(
                                              IconButton(
                                                style: IconButton.styleFrom(
                                                  backgroundColor: isAccepted
                                                      ? ColorsConst.iconGrey
                                                      : ColorsConst.violet,
                                                  minimumSize: const Size(
                                                    40.0,
                                                    40.0,
                                                  ),
                                                ),
                                                icon: const Icon(
                                                  Icons.qr_code_rounded,
                                                  color: ColorsConst.white,
                                                ),
                                                onPressed: isAccepted
                                                    ? notifier
                                                          .showPickedUpMessage
                                                    : () => notifier
                                                          .goToScanerPage(
                                                            id: id,
                                                          ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                  Expanded(
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: DataTable(
                                        columns: const [
                                          DataColumn(
                                            label: HeadingText('Box No.'),
                                          ),
                                          DataColumn(
                                            label: HeadingText('No. of Prints'),
                                          ),
                                          DataColumn(
                                            label: HeadingText(
                                              'No. of Toolkit',
                                            ),
                                          ),
                                          DataColumn(
                                            label: HeadingText('No. of Liquid'),
                                          ),
                                          DataColumn(
                                            label: HeadingText('Received By'),
                                          ),
                                        ],
                                        rows: List.generate(
                                          state.inventoryDetail.length,
                                          (index) {
                                            final data =
                                                state.inventoryDetail[index];
                                            return DataRow(
                                              cells: [
                                                DataCell(
                                                  DataText(data['boxNo'] ?? ''),
                                                ),
                                                DataCell(
                                                  DataText(
                                                    data['noOfPrints']
                                                            ?.toString() ??
                                                        '',
                                                  ),
                                                ),
                                                DataCell(
                                                  DataText(
                                                    data['toolkit']
                                                            ?.toString() ??
                                                        '',
                                                  ),
                                                ),
                                                DataCell(
                                                  DataText(
                                                    data['liquidItem']
                                                            ?.toString() ??
                                                        '',
                                                  ),
                                                ),
                                                DataCell(
                                                  DataText(
                                                    data['userName'] ?? '',
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    );
            },
            error: (error, stackTrace) => const Center(
              child: Text(
                'Error',
                style: TextStyle(color: ColorsConst.textDarkBlack),
              ),
            ),
            loading: () => const CustomLoader(),
          ),
        ),
      ),
    );
  }
}
