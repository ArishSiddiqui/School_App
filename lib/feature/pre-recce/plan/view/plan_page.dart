import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/plan_riverpod.dart';
import 'widgets/widgets.dart';

class PlanPage extends ConsumerStatefulWidget {
  final int projectID;
  final String projectName;
  const PlanPage({
    required this.projectID,
    required this.projectName,
    super.key,
  });

  @override
  ConsumerState<PlanPage> createState() => PlanPageState();
}

class PlanPageState extends ConsumerState<PlanPage> {
  @override
  initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) async => await ref
          .read(planProvider.notifier)
          .loadPlansByProjectID(projectID: widget.projectID),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(planProvider);
    final notifier = ref.read(planProvider.notifier);
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true),
      body: SafeArea(
        child: state.status == ApiStatus.loading
            ? const CustomLoader()
            : state.plans.isEmpty
            ? const CustomNoDataWidget(heading: "No plans found")
            : Column(
                children: [
                  const SizedBox(height: 16.0),
                  Text(
                    widget.projectName,
                    style: const TextStyle(
                      fontSize: 18.0,
                      color: ColorsConst.textDarkBlack,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      itemCount: state.plans.length,
                      itemBuilder: (context, index) => PlanTile(
                        name: state.plans[index]["schoolName"],
                        plannedSqft: state.plans[index]["plannedSqft"],
                        preRecceSqft: state.plans[index]["preRecceSqft"],
                        onIconButtonTap: () {},
                        onTileTap: () => notifier.goToRoomPage(
                          schoolID: state.plans[index]["schoolId"],
                          schoolName: state.plans[index]["schoolName"],
                        ),
                      ),
                      separatorBuilder: (_, __) => const Divider(
                        height: 0.0,
                        color: ColorsConst.borderGrey,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
