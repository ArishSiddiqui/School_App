import 'package:equatable/equatable.dart';

class LanguageState extends Equatable {
  final String selectedLangugae;
  const LanguageState({this.selectedLangugae = ""});

  LanguageState copywith({String? selectedLangugae}) {
    return LanguageState(
      selectedLangugae: selectedLangugae ?? this.selectedLangugae,
    );
  }

  @override
  List<Object?> get props => [selectedLangugae];
}
