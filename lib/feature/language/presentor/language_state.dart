import 'package:equatable/equatable.dart';

class LanguageState extends Equatable {
  final Map<String, dynamic> selectedLangugae;
  const LanguageState({this.selectedLangugae = const {}});

  LanguageState copywith({Map<String, dynamic>? selectedLangugae}) {
    return LanguageState(
      selectedLangugae: selectedLangugae ?? this.selectedLangugae,
    );
  }

  @override
  List<Object?> get props => [selectedLangugae];
}
