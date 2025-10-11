import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class PostRecceWallState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> panels;
  final List<Map<String, dynamic>> wallImages;
  final List<Map<String, dynamic>> selectedConditions;
  final List<Map<String, dynamic>> panelImages;
  final List<String> uploadedPanelImages;
  const PostRecceWallState({
    this.status = ApiStatus.initial,
    this.panels = const <Map<String, dynamic>>[],
    this.wallImages = const <Map<String, dynamic>>[],
    this.selectedConditions = const <Map<String, dynamic>>[],
    this.panelImages = const <Map<String, dynamic>>[],
    this.uploadedPanelImages = const <String>[],
  });

  PostRecceWallState copywith({
    List<Map<String, dynamic>>? panels,
    List<Map<String, dynamic>>? wallImages,
    ApiStatus? status,
    List<Map<String, dynamic>>? selectedConditions,
    List<Map<String, dynamic>>? panelImages,
    List<String>? uploadedPanelImages,
  }) {
    return PostRecceWallState(
      status: status ?? this.status,
      panels: panels ?? this.panels,
      wallImages: wallImages ?? this.wallImages,
      selectedConditions: selectedConditions ?? this.selectedConditions,
      panelImages: panelImages ?? this.panelImages,
      uploadedPanelImages: uploadedPanelImages ?? this.uploadedPanelImages,
    );
  }

  @override
  List<Object?> get props => [
    status,
    panels,
    wallImages,
    selectedConditions,
    panelImages,
    uploadedPanelImages,
  ];
}
