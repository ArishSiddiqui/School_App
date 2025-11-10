import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/project_riverpod.dart';

class UploadVriImagesPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> schoolData;
  const UploadVriImagesPage({required this.schoolData, super.key});

  @override
  ConsumerState<UploadVriImagesPage> createState() =>
      _UploadVriImagesPageState();
}

class _UploadVriImagesPageState extends ConsumerState<UploadVriImagesPage> {
  final ValueNotifier<List<String>> _imagesNotifier =
      ValueNotifier<List<String>>(<String>[]);
  final ImagePicker _picker = ImagePicker();

  List<String> replaceTildeWithBaseUrl(List<String> paths) {
    return paths.map((path) {
      return path.replaceAll("~", AppConst.imgBaseUrl);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    final List<String> replacedImgPaths = replaceTildeWithBaseUrl(
      List<String>.from(widget.schoolData["vriImageUrlList"] ?? []),
    );
    _imagesNotifier.value = replacedImgPaths;
  }

  @override
  Widget build(BuildContext context) {
    final bool uploadImages =
        ((widget.schoolData["vriImageUrlList"] ?? []) as List).isEmpty;
    final state = ref.watch(projectProvider);
    final notifier = ref.read(projectProvider.notifier);
    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        title: uploadImages ? "Upload VRI Images" : "VRI Images",
      ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          padding: const EdgeInsets.all(16.0),
          child: state.status == ApiStatus.loading
              ? const CustomLoader()
              : ValueListenableBuilder(
                  valueListenable: _imagesNotifier,
                  builder: (context, images, _) {
                    return Column(
                      children: [
                        Expanded(
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: images.length < 6 && uploadImages
                                ? images.length + 1
                                : images.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12.0,
                                  mainAxisSpacing: 12.0,
                                ),
                            itemBuilder: (context, index) =>
                                images.length < 6 && index == images.length
                                ? GestureDetector(
                                    onTap: () async {
                                      final image = await _picker.pickImage(
                                        source: ImageSource.camera,
                                      );
                                      if (image != null) {
                                        final updatedImages = List<String>.from(
                                          images,
                                        )..add(image.path);
                                        _imagesNotifier.value = updatedImages;
                                      }
                                    },
                                    child: DottedBorder(
                                      radius: const Radius.circular(8.0),
                                      borderType: BorderType.RRect,
                                      strokeWidth: 0.5,
                                      color: ColorsConst.purple,
                                      dashPattern: const [8, 2],
                                      child: Container(
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8.0,
                                          ),
                                          color: ColorsConst.lightPurple,
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.add,
                                              color: ColorsConst.violet
                                                  .withValues(alpha: 0.5),
                                            ),
                                            Text(
                                              "Add Photo",
                                              style: TextStyle(
                                                color: ColorsConst.violet
                                                    .withValues(alpha: 0.5),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: () => notifier.goToImageViewerPage(
                                      images[index],
                                      isNetwork: !uploadImages,
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          8.0,
                                        ),
                                        border: Border.all(
                                          color: ColorsConst.violet.withValues(
                                            alpha: 0.15,
                                          ),
                                        ),
                                        image: DecorationImage(
                                          image: uploadImages
                                              ? FileImage(File(images[index]))
                                              : NetworkImage(images[index]),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      child: !uploadImages
                                          ? null
                                          : Stack(
                                              children: [
                                                Positioned(
                                                  right: 0.0,
                                                  child: IconButton(
                                                    style: IconButton.styleFrom(
                                                      backgroundColor:
                                                          ColorsConst.black
                                                              .withValues(
                                                                alpha: 0.4,
                                                              ),
                                                    ),
                                                    onPressed: () {
                                                      final updatedImages =
                                                          List<String>.from(
                                                            images,
                                                          )..removeAt(index);
                                                      _imagesNotifier.value =
                                                          updatedImages;
                                                    },
                                                    icon: const Icon(
                                                      Icons
                                                          .delete_outline_rounded,
                                                      color: ColorsConst.white,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                          ),
                        ),
                        if (uploadImages) ...[
                          const SizedBox(height: 16.0),
                          CustomButton(
                            name: "Upload Images",
                            onTap: () => notifier.uploadVRIData(
                              images: images,
                              schoolData: widget.schoolData,
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
        ),
      ),
    );
  }
}
