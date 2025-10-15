// import 'package:can_image/core/const/color_const.dart';
// import 'package:can_image/core/custom/custom.dart';
// import 'package:flutter/material.dart';
//
// class ConsentFormPage extends StatefulWidget {
//   const ConsentFormPage({super.key});
//
//   @override
//   State<ConsentFormPage> createState() => _ConsentFormPageState();
// }
//
// class _ConsentFormPageState extends State<ConsentFormPage> {
//   final _fromKey = GlobalKey<FromState>();
//
//   // Controllers
//   final classroomsController = TextEditingController();
//   final adjustmentsController = TextEditingController();
//   final electricianContactController = TextEditingController();
//   final primaryNameController = TextEditingController();
//   final primaryPhoneController = TextEditingController();
//   final principalNameController = TextEditingController();
//   final dayShiftGuardPhoneController = TextEditingController();
//   final nightShiftGuardPhoneController = TextEditingController();
//   final schoolLanguageController = TextEditingController();
//   final workingHoursController = TextEditingController();
//   final schoolHolidayController = TextEditingController();
//
//   // From variables
//   String? electricianAvailability;
//   bool principalConsent = false;
//   String? nightShiftGuard;
//   String? schoolGenderType;
//   String? weekendWorkAllowed;
//
//
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar:AppBar(
//         backgroundColor: ColorsConst.white,
//         title: const Text(
//           "Consent From School Project",
//           style: TextStyle(
//             color: ColorsConst.black,
//             fontWeight: FontWeight.w600,
//             fontSize: 20,
//           ),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(10),
//       child: Card(
//         color: ColorsConst.lightYellow,
//         elevation: 1,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//         child: Padding(
//           padding: const EdgeInsets.all(20),
//           child: Form(
//             key: _fromKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 sectionTitle("A. Product Introduction"),
//                 const Text(
//                   "Please read  below for a brief introduction to our product and the nature of the installation work. \n\n [Insert your product introduct here ] ",
//                   style:  TextStyle(color: ColorsConst.black , height: 1.4),
//                 ),
//                 divider(),
//                 sectionTile("B. School Details"),
//                 CustomTextField("School Language / Medium *",),
//                 controller:
//               ],
//             ),
//           ),
//         ),
//       ),
//       ),
//     );
//   }
// }


import 'package:can_image/core/const/color_const.dart';
import 'package:can_image/core/custom/custom.dart';
import 'package:flutter/material.dart';
import 'package:signature/signature.dart';

class ConsentFormPage extends StatefulWidget {
  const ConsentFormPage({super.key});

  @override
  State<ConsentFormPage> createState() => _ConsentFormPageState();
}

class _ConsentFormPageState extends State<ConsentFormPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final classroomsController = TextEditingController();
  final adjustmentsController = TextEditingController();
  final electricianContactController = TextEditingController();
  final primaryNameController = TextEditingController();
  final primaryPhoneController = TextEditingController();
  final principalNameController = TextEditingController();
  final dayShiftGuardPhoneController = TextEditingController();
  final nightShiftGuardPhoneController = TextEditingController();
  final schoolLanguageController = TextEditingController();
  final workingHoursController = TextEditingController();
  final schoolHolidayController = TextEditingController();

  // Form variables
  String? electricianAvailability;
  bool principalConsent = false;
  String? nightShiftGuard;
  String? schoolGenderType;
  String? weekendWorkAllowed;
  TimeOfDay? startTime;
  TimeOfDay? closeTime;
  List<String> selectedDays = [];
  DateTime? selectedDate;

  final signatureController = SignatureController(
    penStrokeWidth: 2,
    penColor: ColorsConst.black,
  );

  Future<void> pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          startTime = picked;
        } else {
          closeTime = picked;
        }
      });
    }
  }

  Future<void> pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void submitForm() async {
    if (_formKey.currentState!.validate() &&
        principalConsent &&
        selectedDate != null &&
        !signatureController.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Form submitted successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all required fields.')),
      );
    }
  }

  TimeOfDay? selectedStartTime;
  TimeOfDay? selectedCloseTime;

  @override
  void dispose() {
    classroomsController.dispose();
    adjustmentsController.dispose();
    electricianContactController.dispose();
    primaryNameController.dispose();
    primaryPhoneController.dispose();
    principalNameController.dispose();
    dayShiftGuardPhoneController.dispose();
    nightShiftGuardPhoneController.dispose();
    schoolLanguageController.dispose();
    workingHoursController.dispose();
    schoolHolidayController.dispose();
    signatureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorsConst.white,
        title: const Text(
          "Consent Form – School Project",
          style: TextStyle(
            color: ColorsConst.black,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: Card(
          color: ColorsConst.lightYellow,
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sectionTitle("A. Product Introduction"),
                  const Text(
                    "Please read below for a brief introduction to our product and the nature of the installation work.\n\n[Insert your product introduction here]",
                    style: TextStyle(color: ColorsConst.black, height: 1.4),
                  ),
                  divider(),

                  sectionTitle("B. School Details"),
                  customTextField(
                    "School Language / Medium *",
                    controller: schoolLanguageController,
                  ),

                  label("School Gender Type *"),
                  radioGroup(
                    groupValue: schoolGenderType,
                    onChanged: (v) => setState(() => schoolGenderType = v),
                    options: const [
                      "Girl School",
                      "Boy School",
                      "Coed School",
                    ],
                  ),

                  label("School Timings *"),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: SizedBox(
                            height: 46, // short height
                            child: CustomButton(
                              name: selectedStartTime == null
                                  ? "Pick Start Time"
                                  : "Start: ${selectedStartTime!.format(context)}",
                              onTap: () async {
                                final TimeOfDay? picked = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.now(),
                                );
                                if (picked != null) {
                                  setState(() {
                                    selectedStartTime = picked;
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: SizedBox(
                            height: 46, // short height
                            child: CustomButton(
                              name: selectedCloseTime == null
                                  ? "Pick Close Time"
                                  : "Close: ${selectedCloseTime!.format(context)}",
                              onTap: () async {
                                final TimeOfDay? picked = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.now(),
                                );
                                if (picked != null) {
                                  setState(() {
                                    selectedCloseTime = picked;
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  label("School Days *"),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
                        .map(
                          (day) => FilterChip(
                        label: Text(day),
                        selected: selectedDays.contains(day),
                        onSelected: (selected) {
                          setState(() {
                            selected
                                ? selectedDays.add(day)
                                : selectedDays.remove(day);
                          });
                        },
                        selectedColor: ColorsConst.indigo.withOpacity(0.15),
                        checkmarkColor: ColorsConst.indigo,
                        labelStyle: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: selectedDays.contains(day)
                              ? ColorsConst.indigo
                              : Colors.black87,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                          side: BorderSide(
                            color: selectedDays.contains(day)
                                ? ColorsConst.indigo
                                : Colors.grey.shade400,
                          ),
                        ),
                        backgroundColor: Colors.white, // optional clean background
                        elevation: 1, // light shadow for depth
                      ),
                    )
                        .toList(),
                  ),


                  customTextField(
                    "Working Hours Permitted *",
                    controller: workingHoursController,
                  ),

                  label("Can we work on weekends? *"),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start, // aligns left
                    children: [
                      for (var option in ["Yes", "No"])
                        Row(
                          children: [
                            Radio<String>(
                              value: option,
                              groupValue: weekendWorkAllowed,
                              onChanged: (v) =>
                                  setState(() => weekendWorkAllowed = v),
                            ),
                            Text(option),
                            const SizedBox(width: 50), // space between options
                          ],
                        ),
                    ],
                  ),

                  divider(),
                  sectionTitle("C. Classroom Coverage Details"),
                  customTextField(
                    "Number of Classrooms to be Covered *",
                    controller: classroomsController,
                    keyboardType: TextInputType.number,
                  ),

                  divider(),
                  sectionTitle("D. Classroom Adjustments & Team Schedule"),
                  customTextField(
                    "Adjustments/Suggestions for \nAdditionalWorking Hours *",
                    controller: adjustmentsController,
                    maxLines: 4,
                  ),

                  divider(),
                  sectionTitle("E. Availability of School Electrician"),
                  Row(
                    children: ["Yes", "No"].map((option) {
                      return Row(
                        children: [
                          Radio<String>(
                            value: option,
                            groupValue: electricianAvailability,
                            onChanged: (v) => setState(() => electricianAvailability = v),
                          ),
                          Text(option),
                          const SizedBox(width: 50), // spacing between options
                        ],
                      );
                    }).toList(),
                  ),

                  if (electricianAvailability == "Yes")
                    customTextField(
                      "Name and Contact Number of Electrician",
                      controller: electricianContactController,
                    ),

                  customTextField(
                    "School Holiday Details *",
                    controller: schoolHolidayController,
                  ),

                  divider(),
                  sectionTitle("F. Contact Person Details"),
                  customTextField(
                    "Primary Contact Person – Name *",
                    controller: primaryNameController,
                  ),
                  customTextField(
                    "Phone Number *",
                    controller: primaryPhoneController,
                    keyboardType: TextInputType.phone,
                  ),

                  DropdownButtonFormField<String>(
                    value: nightShiftGuard,
                    hint: const Text("Security Guard"),
                    onChanged: (value) =>
                        setState(() => nightShiftGuard = value),
                    items: ["Day Shift", "Night Shift"]
                        .map(
                          (name) =>
                          DropdownMenuItem(value: name, child: Text(name)),
                    )
                        .toList(),
                    decoration: inputDecoration(),
                  ),

                  customTextField(
                    "Day Shift Guard – Phone Number",
                    controller: dayShiftGuardPhoneController,
                    keyboardType: TextInputType.phone,
                  ),
                  customTextField(
                    "Night Shift Guard – Phone Number",
                    controller: nightShiftGuardPhoneController,
                    keyboardType: TextInputType.phone,
                  ),

                  divider(),
                  sectionTitle("G. Principal’s Consent & Operational Steps"),
                  CheckboxListTile(
                    value: principalConsent,
                    onChanged: (val) => setState(() => principalConsent = val!),
                    title: const Text(
                      "I, the principal, have verified the above information and provide my consent.",
                      style: TextStyle(fontSize: 14),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                  customTextField(
                    "Principal’s Name *",
                    controller: principalNameController,
                  ),

                  label("Principal’s Signature (Sign Below):"),
                  Container(
                    height: 130,
                    padding: const EdgeInsets.all(8), // optional padding inside
                    decoration: BoxDecoration(
                      color: ColorsConst.white,
                      borderRadius: BorderRadius.circular(10), // smooth curved edges
                      border: Border.all(color: ColorsConst.iconGrey, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: ColorsConst.iconGrey.withOpacity(0.2),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3), // shadow position
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20), // same radius for signature area
                      child: Signature(
                        controller: signatureController,
                        backgroundColor: ColorsConst.white,
                      ),
                    ),
                  ),

                  TextButton(
                    onPressed: () => signatureController.clear(),
                    child: const Text("Clear"),
                  ),

                  TextFormField(
                    controller: TextEditingController(
                      text: selectedDate == null
                          ? ''
                          : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                    ),
                    readOnly: true, // disables typing, opens date picker on tap
                    decoration: InputDecoration(
                      labelText: "Date*",
                      labelStyle: const TextStyle(
                        color: ColorsConst.black,
                        fontWeight: FontWeight.w500,
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today, size: 20, color: ColorsConst.black),
                        onPressed: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                      ),
                      enabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: ColorsConst.purple, width: 1.5),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: ColorsConst.violet, width: 2),
                      ),
                    ),
                    onTap: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() {
                          selectedDate = picked;
                        });
                      }
                    },
                  ),


                  const SizedBox(height: 20),
                  Center(
                    child: CustomButton(name: "Submit Form", onTap: submitForm),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ------------------- UI HELPERS -------------------

  InputDecoration inputDecoration() {
    return InputDecoration(
      border: const UnderlineInputBorder(),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: ColorsConst.violet),
      ),
    );
  }

  Widget customTextField(
      String labelText, {
        TextEditingController? controller,
        int maxLines = 1,
        TextInputType? keyboardType,
      }) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: labelText),
        validator: (val) => val!.isEmpty ? 'Required' : null,
      ),
    );
  }

  Widget label(String text) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 4),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        color: ColorsConst.black,
      ),
    ),
  );

  Widget sectionTitle(String title) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: ColorsConst.black,
      ),
    ),
  );

  Widget divider() => const Divider(height: 28);

  Widget radioGroup({
    required String? groupValue,
    required Function(String?) onChanged,
    required List<String> options,
  }) {
    return Column(
      children: options
          .map(
            (opt) => RadioListTile<String>(
          title: Text(opt),
          value: opt,
          groupValue: groupValue,
          onChanged: onChanged,
          activeColor: ColorsConst.violet,
          contentPadding: EdgeInsets.zero,
        ),
      )
          .toList(),
    );
  }

  Widget timeButton(BuildContext context, String text, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorsConst.violet,
        foregroundColor: ColorsConst.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(text, style: const TextStyle(fontSize: 13)),
    );
  }
}
