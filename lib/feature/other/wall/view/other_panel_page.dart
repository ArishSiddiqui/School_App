// import 'dart:io';

// import 'package:dotted_border/dotted_border.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_svg/flutter_svg.dart';

// import '../../../../config/navigation/navigator.dart';
// import '../../../../core/const/app_const.dart';
// import '../../../../core/const/asset_const.dart';
// import '../../../../core/const/color_const.dart';
// import '../../../../core/custom/custom.dart';
// import '../presentor/other_wall_riverpod.dart';
// import 'widgets/widgets.dart';

// class OtherPanelPage extends ConsumerStatefulWidget {
//   final Map<String, dynamic> wallData;
//   final Map<String, dynamic> panelData;
//   final bool isSynced;
//   final String folderAppendedPath;
//   const OtherPanelPage({
//     required this.wallData,
//     required this.panelData,
//     required this.isSynced,
//     required this.folderAppendedPath,
//     super.key,
//   });

//   @override
//   ConsumerState<OtherPanelPage> createState() => _OtherPanelPageState();
// }

// class _OtherPanelPageState extends ConsumerState<OtherPanelPage> {
//   final TextEditingController remarkController = TextEditingController();
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

//   @override
//   initState() {
//     super.initState();
//     initialize();
//   }

//   initialize() {
//     final List<Map<String, dynamic>> result =
//         ((widget.panelData["remark"] ?? []) as List)
//             .map<Map<String, dynamic>>((c) => Map<String, dynamic>.from(c))
//             .toList();
//     final List<Map<String, dynamic>> panelImages =
//         ((widget.panelData["panelImagesToUpload"] ?? []) as List)
//             .map<Map<String, dynamic>>((c) => Map<String, dynamic>.from(c))
//             .toList();
//     final List<String> uploadedPanelImages =
//         widget.panelData["panelImages"] is String
//         ? widget.panelData["panelImages"].toString().split(" | ")
//         : ((widget.panelData["panelImages"] ?? []) as List)
//               .map<String>((c) => c.toString())
//               .toList();
//     final List<String> conditions = result
//         .map<String>((r) => r["name"])
//         .toList();
//     remarkController.text = conditions.join(", ");

//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       final notifier = ref.read(postRecceWallProvider.notifier);
//       notifier.updateSelectedCondition(result);
//       notifier.updatePanelImages(panelImages);
//       notifier.updateUploadedPanelImages(uploadedPanelImages);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final String imgPath = widget.wallData["designerPhotoUrl"];
//     final state = ref.watch(postRecceWallProvider);
//     final notifier = ref.read(postRecceWallProvider.notifier);

//     return Scaffold(
//       appBar: const CustomAppBar(showBackButton: true, title: "Panel"),
//       body: SafeArea(
//         child: Container(
//           width: double.infinity,
//           height: double.infinity,
//           decoration: const BoxDecoration(gradient: lightIndigoGradient),
//           child: state.status == ApiStatus.loading
//               ? const CustomLoader()
//               : Column(
//                   children: [
//                     Expanded(
//                       child: Form(
//                         key: _formKey,
//                         child: ListView(
//                           padding: const EdgeInsets.all(16.0),
//                           children: [
//                             GestureDetector(
//                               onTap: () => Head.to(
//                                 AppPages.imageViewer,
//                                 arguments: VideoImageViewerData(
//                                   path: imgPath,
//                                   isNetwork: true,
//                                 ),
//                               ),
//                               child: AspectRatio(
//                                 aspectRatio: 16 / 9,
//                                 child: Container(
//                                   width: double.infinity,
//                                   decoration: BoxDecoration(
//                                     borderRadius: BorderRadius.circular(10.0),
//                                     color: ColorsConst.bgGrey,
//                                     image: DecorationImage(
//                                       image: NetworkImage(imgPath),
//                                       fit: BoxFit.cover,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(height: 16.0),
//                             CustomTextField(
//                               canEdit: false,
//                               onTap: widget.isSynced
//                                   ? null
//                                   : () async {
//                                       final List<Map<String, dynamic>>? result =
//                                           await showDialog<
//                                             List<Map<String, dynamic>>
//                                           >(
//                                             context:
//                                                 navigatorKey.currentContext ??
//                                                 context,
//                                             barrierDismissible: false,
//                                             builder: (context) {
//                                               return AlertDialog(
//                                                 shape: RoundedRectangleBorder(
//                                                   borderRadius:
//                                                       BorderRadius.circular(
//                                                         12.0,
//                                                       ),
//                                                 ),
//                                                 contentPadding: EdgeInsets.zero,
//                                                 content:
//                                                     SelectWallConditionDialog(
//                                                       selectedItems: state
//                                                           .selectedConditions,
//                                                     ),
//                                               );
//                                             },
//                                           );
//                                       if (result != null) {
//                                         final List<String> conditions = result
//                                             .map<String>((r) => r["name"])
//                                             .toList();
//                                         remarkController.text = conditions.join(
//                                           ", ",
//                                         );
//                                         notifier.updateSelectedCondition(
//                                           result,
//                                         );
//                                       }
//                                     },
//                               label: "Execution Remark",
//                               maxLines: 3,
//                               controller: remarkController,
//                               validator: (val) {
//                                 if (val == null || val.trim().isEmpty) {
//                                   return "Required";
//                                 }
//                                 return null;
//                               },
//                             ),
//                             if (state.uploadedPanelImages.isNotEmpty) ...[
//                               const SizedBox(height: 16.0),
//                               QuestionText(
//                                 text: "Uploaded Panel Photos",
//                                 sndWidget: SvgPicture.asset(AssetIcons.images),
//                               ),
//                               const SizedBox(height: 16.0),
//                               GridView.builder(
//                                 shrinkWrap: true,
//                                 physics: const NeverScrollableScrollPhysics(),
//                                 itemCount: state.uploadedPanelImages.length,
//                                 gridDelegate:
//                                     const SliverGridDelegateWithFixedCrossAxisCount(
//                                       crossAxisCount: 2,
//                                       crossAxisSpacing: 4.0,
//                                       mainAxisSpacing: 4.0,
//                                     ),
//                                 itemBuilder: (context, index) =>
//                                     GestureDetector(
//                                       onTap: () => notifier.goToImageViewerPage(
//                                         state.uploadedPanelImages[index],
//                                         isNetwork: true,
//                                       ),
//                                       child: Container(
//                                         decoration: BoxDecoration(
//                                           borderRadius: BorderRadius.circular(
//                                             8.0,
//                                           ),
//                                           border: Border.all(
//                                             color: ColorsConst.violet
//                                                 .withValues(alpha: 0.15),
//                                           ),
//                                           image: DecorationImage(
//                                             image: NetworkImage(
//                                               state.uploadedPanelImages[index],
//                                             ),
//                                             fit: BoxFit.cover,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                               ),
//                             ],
//                             const SizedBox(height: 16.0),
//                             QuestionText(
//                               text: "Panel Photos",
//                               sndWidget: SvgPicture.asset(AssetIcons.images),
//                             ),
//                             const SizedBox(height: 16.0),
//                             GridView.builder(
//                               shrinkWrap: true,
//                               physics: const NeverScrollableScrollPhysics(),
//                               itemCount:
//                                   state.panelImages.length < 6 &&
//                                       !widget.isSynced
//                                   ? state.panelImages.length + 1
//                                   : state.panelImages.length,
//                               gridDelegate:
//                                   const SliverGridDelegateWithFixedCrossAxisCount(
//                                     crossAxisCount: 2,
//                                     crossAxisSpacing: 4.0,
//                                     mainAxisSpacing: 4.0,
//                                   ),
//                               itemBuilder: (context, index) =>
//                                   state.panelImages.length < 6 &&
//                                       index == state.panelImages.length
//                                   ? GestureDetector(
//                                       onTap: () => notifier.pickPanelImage(
//                                         folderAppendedPath:
//                                             widget.folderAppendedPath,
//                                       ),
//                                       child: DottedBorder(
//                                         radius: const Radius.circular(8.0),
//                                         borderType: BorderType.RRect,
//                                         strokeWidth: 0.5,
//                                         color: ColorsConst.purple,
//                                         dashPattern: const [8, 2],
//                                         child: Container(
//                                           alignment: Alignment.center,
//                                           decoration: BoxDecoration(
//                                             borderRadius: BorderRadius.circular(
//                                               8.0,
//                                             ),
//                                             color: ColorsConst.lightPurple,
//                                           ),
//                                           child: Column(
//                                             mainAxisAlignment:
//                                                 MainAxisAlignment.center,
//                                             crossAxisAlignment:
//                                                 CrossAxisAlignment.center,
//                                             children: [
//                                               Icon(
//                                                 Icons.add,
//                                                 color: ColorsConst.violet
//                                                     .withValues(alpha: 0.5),
//                                               ),
//                                               Text(
//                                                 "Add Photo",
//                                                 style: TextStyle(
//                                                   color: ColorsConst.violet
//                                                       .withValues(alpha: 0.5),
//                                                   fontWeight: FontWeight.w600,
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       ),
//                                     )
//                                   : GestureDetector(
//                                       onTap: () => notifier.goToImageViewerPage(
//                                         state.panelImages[index]["imagePath"],
//                                       ),
//                                       child: Container(
//                                         decoration: BoxDecoration(
//                                           borderRadius: BorderRadius.circular(
//                                             8.0,
//                                           ),
//                                           border: Border.all(
//                                             color: ColorsConst.violet
//                                                 .withValues(alpha: 0.15),
//                                           ),
//                                           image: DecorationImage(
//                                             image: FileImage(
//                                               File(
//                                                 state
//                                                     .panelImages[index]["imagePath"],
//                                               ),
//                                             ),
//                                             fit: BoxFit.cover,
//                                           ),
//                                         ),
//                                         child: widget.isSynced
//                                             ? null
//                                             : Stack(
//                                                 children: [
//                                                   Positioned(
//                                                     right: 0.0,
//                                                     child: IconButton(
//                                                       style:
//                                                           IconButton.styleFrom(
//                                                             backgroundColor:
//                                                                 ColorsConst
//                                                                     .black
//                                                                     .withValues(
//                                                                       alpha:
//                                                                           0.4,
//                                                                     ),
//                                                           ),
//                                                       onPressed: () => notifier
//                                                           .deletePanelImage(
//                                                             index: index,
//                                                           ),
//                                                       icon: const Icon(
//                                                         Icons
//                                                             .delete_outline_rounded,
//                                                         color:
//                                                             ColorsConst.white,
//                                                       ),
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                       ),
//                                     ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: CustomButton(
//                         name: "Save",
//                         onTap: () {
//                           if (_formKey.currentState?.validate() ?? false) {
//                             notifier.updatePanel(
//                               id: widget.panelData["panelId"].toString(),
//                               wallID: widget.panelData["wallId"].toString(),
//                             );
//                           }
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//         ),
//       ),
//     );
//   }
// }
