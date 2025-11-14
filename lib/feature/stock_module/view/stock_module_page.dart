import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/const/app_const.dart';
import '../../../core/const/color_const.dart';
import '../../../core/custom/custom.dart';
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
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        shape: const CircleBorder(),
        backgroundColor: ColorsConst.violet,
        onPressed: notifier.goToScanerPage,
        child: const Icon(Icons.qr_code_rounded, color: ColorsConst.white),
      ),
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
                          ? NoRecordFound(onRefresh: notifier.refreshIssue)
                          : SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.only(bottom: 80.0),
                                child: DataTable(
                                  columns: const [
                                    DataColumn(label: _HeadingText('Date')),
                                    DataColumn(
                                      label: _HeadingText('Ticked ID'),
                                    ),
                                    DataColumn(label: _HeadingText('Project')),
                                    DataColumn(label: _HeadingText('School')),
                                    DataColumn(label: _HeadingText('Assist')),
                                    DataColumn(
                                      label: _HeadingText('Description'),
                                    ),
                                    DataColumn(label: _HeadingText('Status')),
                                    DataColumn(
                                      label: _HeadingText('Close Date'),
                                    ),
                                  ],
                                  rows: List.generate(
                                    state.allInvetory.length,
                                    (index) {
                                      final data = state.allInvetory[index];
                                      return DataRow(
                                        cells: [
                                          DataCell(
                                            _DataText(data['lrNo'] ?? ''),
                                          ),
                                          DataCell(
                                            _DataText(
                                              data['transporterName'] ?? '',
                                            ),
                                          ),
                                          DataCell(
                                            _DataText(
                                              data['modeOfTransport'] ?? '',
                                            ),
                                          ),
                                          DataCell(
                                            _DataText(
                                              data['projectcode'] ?? '',
                                            ),
                                          ),
                                          DataCell(
                                            _DataText(
                                              data['noOfPrints']?.toString() ??
                                                  '',
                                            ),
                                          ),
                                          DataCell(
                                            _DataText(
                                              data['noOfToolkit']?.toString() ??
                                                  '',
                                            ),
                                          ),
                                          DataCell(
                                            _DataText(
                                              data['noOfLiquid']?.toString() ??
                                                  '',
                                            ),
                                          ),
                                          DataCell(
                                            _DataText(
                                              data['estimateTime'] ?? '',
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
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

class _HeadingText extends StatelessWidget {
  final String text;
  const _HeadingText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15.0,
        color: ColorsConst.textDarkBlack,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _DataText extends StatelessWidget {
  final String text;
  const _DataText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14.0,
        color: ColorsConst.textDarkBlack,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
