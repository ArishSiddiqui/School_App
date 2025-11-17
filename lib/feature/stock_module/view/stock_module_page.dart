import 'package:can_image/core/extensions/custom_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/navigation/navigator.dart';
import '../../../core/const/app_const.dart';
import '../../../core/const/color_const.dart';
import '../../../core/custom/custom.dart';
import '../../../core/utils/custom_utils.dart';
import '../presentor/stock_module_riverpod.dart';
import 'widgets/widgets.dart';

class StockModulePage extends ConsumerWidget {
  const StockModulePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(stockModuleProvider);
    final notifier = ref.read(stockModuleProvider.notifier);
    final getIssues = ref.watch(getAllInventoryProvider);
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true, title: "Stock Module"),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: lightIndigoGradient),
        child: SafeArea(
          child: getIssues.when(
            data: (_) {
              return state.refreshing
                  ? const CustomLoader()
                  : RefreshIndicator(
                      onRefresh: () async =>
                          ref.invalidate(getAllInventoryProvider),
                      child: state.allInvetory.isEmpty
                          ? NoRecordFound(
                              onRefresh: notifier.refreshStock,
                              description:
                                  "Looks like no stock has been assigned to you yet. Please wait for new updates.",
                            )
                          : SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  DataTable(
                                    columns: const [
                                      DataColumn(label: HeadingText('LR No.')),
                                    ],
                                    rows: List.generate(
                                      state.allInvetory.length,
                                      (index) {
                                        final data = state.allInvetory[index];
                                        return DataRow(
                                          cells: [
                                            DataCell(
                                              GestureDetector(
                                                onTap: () {
                                                  if ((data["id"]?.toString() ??
                                                          "")
                                                      .isEmpty) {
                                                    showCustomSnackBar(
                                                      message:
                                                          "ID not found. Please contact the tech team.",
                                                    );
                                                    return;
                                                  }
                                                  ref.invalidate(
                                                    getInventoryDetailProvider,
                                                  );
                                                  Head.to(
                                                    AppPages.inventoryDetail,
                                                    arguments:
                                                        data["id"]
                                                            ?.toString() ??
                                                        "",
                                                  );
                                                },
                                                child: DataText(
                                                  data['lrNo'] ?? '',
                                                  style: const TextStyle(
                                                    fontSize: 14.0,
                                                    decoration: TextDecoration
                                                        .underline,
                                                    decorationColor:
                                                        ColorsConst.violet,
                                                    color: ColorsConst.violet,
                                                    fontWeight: FontWeight.w500,
                                                  ),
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
                                      padding: const EdgeInsets.only(
                                        bottom: 80.0,
                                      ),
                                      child: DataTable(
                                        columns: const [
                                          DataColumn(
                                            label: HeadingText('Dispatch Date'),
                                          ),
                                          DataColumn(
                                            label: HeadingText('Driver Name'),
                                          ),
                                          DataColumn(
                                            label: HeadingText('Mode'),
                                          ),
                                          DataColumn(
                                            label: HeadingText('Project'),
                                          ),
                                          DataColumn(
                                            label: HeadingText('No. of Print'),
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
                                            label: HeadingText('Close Date'),
                                          ),
                                          DataColumn(
                                            label: HeadingText('Status'),
                                          ),
                                        ],
                                        rows: List.generate(
                                          state.allInvetory.length,
                                          (index) {
                                            final data =
                                                state.allInvetory[index];
                                            return DataRow(
                                              cells: [
                                                DataCell(
                                                  DataText(
                                                    data['date']
                                                            ?.toString()
                                                            .formatToIndianDate() ??
                                                        '',
                                                  ),
                                                ),
                                                DataCell(
                                                  DataText(
                                                    data['transporterName'] ??
                                                        '',
                                                  ),
                                                ),
                                                DataCell(
                                                  DataText(
                                                    data['modeOfTransport'] ??
                                                        '',
                                                  ),
                                                ),
                                                DataCell(
                                                  DataText(
                                                    data['projectcode'] ?? '',
                                                  ),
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
                                                    data['noOfToolkit']
                                                            ?.toString() ??
                                                        '',
                                                  ),
                                                ),
                                                DataCell(
                                                  DataText(
                                                    data['noOfLiquid']
                                                            ?.toString() ??
                                                        '',
                                                  ),
                                                ),
                                                DataCell(
                                                  DataText(
                                                    data['estimateTime']
                                                            ?.toString()
                                                            .formatToIndianDate() ??
                                                        '',
                                                  ),
                                                ),
                                                DataCell(
                                                  DataText(
                                                    data['status'] ?? '',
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
