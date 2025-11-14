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
                          ref.invalidate(getInventoryDetailProvider(id)),
                      child: state.inventoryDetail.isEmpty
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
                                    state.inventoryDetail.length,
                                    (index) {
                                      final data = state.inventoryDetail[index];
                                      return DataRow(
                                        cells: [
                                          DataCell(
                                            _DataText(data['Date'] ?? ''),
                                          ),
                                          DataCell(
                                            _DataText(data['Ticked id'] ?? ''),
                                          ),
                                          DataCell(
                                            _DataText(data['project'] ?? ''),
                                          ),
                                          DataCell(
                                            _DataText(data['school'] ?? ''),
                                          ),
                                          DataCell(
                                            _DataText(data['assist'] ?? ''),
                                          ),
                                          DataCell(
                                            _DataText(
                                              data['Description'] ?? '',
                                            ),
                                          ),
                                          DataCell(
                                            _DataText(data['Status'] ?? ''),
                                          ),
                                          DataCell(
                                            _DataText(data['close data'] ?? ''),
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
