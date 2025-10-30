import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/navigation/navigator.dart';
import '../../../core/const/app_const.dart';
import '../../../core/const/color_const.dart';
import '../../../core/custom/custom.dart';
import '../presentor/raise_issue_riverpod.dart';

class RaiseIssueHistoryPage extends StatelessWidget {
  const RaiseIssueHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true, title: "History"),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: lightIndigoGradient),
        child: SafeArea(
          child: Consumer(
            builder: (context, ref, _) {
              final state = ref.watch(raiseIssueProvider);
              final notifier = ref.read(raiseIssueProvider.notifier);
              final getIssues = ref.watch(getRaisedIssueProvider);
              return getIssues.when(
                data: (_) {
                  return state.refreshing
                      ? const CustomLoader()
                      : RefreshIndicator(
                          onRefresh: () async =>
                              ref.invalidate(getRaisedIssueProvider),
                          child: state.raisedIssue.isEmpty
                              ? _NoRecordFound(onRefresh: notifier.refreshIssue)
                              : SingleChildScrollView(
                                  scrollDirection: Axis.vertical,
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: DataTable(
                                      columns: const [
                                        DataColumn(label: _HeadingText('Date')),
                                        DataColumn(
                                          label: _HeadingText('Ticked ID'),
                                        ),
                                        DataColumn(
                                          label: _HeadingText('Project'),
                                        ),
                                        DataColumn(
                                          label: _HeadingText('School'),
                                        ),
                                        DataColumn(
                                          label: _HeadingText('Assist'),
                                        ),
                                        DataColumn(
                                          label: _HeadingText('Description'),
                                        ),
                                        DataColumn(
                                          label: _HeadingText('Status'),
                                        ),
                                        DataColumn(
                                          label: _HeadingText('Close Date'),
                                        ),
                                      ],
                                      rows: List.generate(
                                        state.raisedIssue.length,
                                        (index) {
                                          final data = state.raisedIssue[index];
                                          return DataRow(
                                            cells: [
                                              DataCell(
                                                _DataText(data['Date'] ?? ''),
                                              ),
                                              DataCell(
                                                _DataText(
                                                  data['Ticked id'] ?? '',
                                                ),
                                              ),
                                              DataCell(
                                                _DataText(
                                                  data['project'] ?? '',
                                                ),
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
                                                _DataText(
                                                  data['close data'] ?? '',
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
              );
            },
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

class _NoRecordFound extends StatelessWidget {
  final void Function()? onRefresh;
  const _NoRecordFound({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "No Issues Found",
            style: TextStyle(
              color: ColorsConst.textDarkBlack,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "You haven’t raised any issues yet.\nClick refresh or upload a new one to get started.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ColorsConst.textBlack,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            spacing: 16.0,
            children: [
              Expanded(
                child: CustomButton(
                  name: "Refresh",
                  onTap: onRefresh,
                  variant: ButtonVariant.outlined,
                ),
              ),
              Expanded(
                child: CustomButton(
                  name: "Raise Issue",
                  onTap: () => Head.back(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
