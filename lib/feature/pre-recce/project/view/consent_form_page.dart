import 'package:can_image/core/const/color_const.dart';
import 'package:can_image/core/custom/custom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:signature/signature.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/utils/custom_utils.dart';
import '../presentor/project_riverpod.dart';

class ConsentFormPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> schoolData;
  const ConsentFormPage({required this.schoolData, super.key});

  @override
  ConsumerState<ConsentFormPage> createState() => _ConsentFormPageState();
}

class _ConsentFormPageState extends ConsumerState<ConsentFormPage> {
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
  final dateController = TextEditingController();

  // Variables
  String? electricianAvailability;
  bool principalConsent = false;
  String? nightShiftGuard;
  String? schoolGenderType;
  String? weekendWorkAllowed;
  TimeOfDay? selectedStartTime;
  TimeOfDay? selectedCloseTime;
  List<String> selectedDays = [];
  File? signatureImg;
  DateTime selectedDate = DateTime.now();

  final signatureController = SignatureController(
    penStrokeWidth: 2,
    penColor: ColorsConst.black,
  );

  @override
  void initState() {
    super.initState();
    // Initialize date display
    dateController.text =
        "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}";
  }

  // --- Date and Time Pickers ---
  Future<void> pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          selectedStartTime = picked;
        } else {
          selectedCloseTime = picked;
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
        dateController.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  Future<void> saveSignatureToTemp(Uint8List signatureBytes) async {
    // Get the temporary directory
    final tempDir = await getTemporaryDirectory();

    // Create a unique file name
    final filePath =
        '${tempDir.path}/signature_${DateTime.now().millisecondsSinceEpoch}.png';

    // Create the file and write bytes
    final file = File(filePath);
    await file.writeAsBytes(signatureBytes);

    // Return the file path
    setState(() {
      signatureImg = file;
    });
  }

  // --- Form Submission ---
  Future<void> submitForm() async {
    if (!_formKey.currentState!.validate()) {
      showCustomSnackBar(message: 'Please fill all required fields.');
      return;
    }
    if (!principalConsent) {
      showCustomSnackBar(message: 'Please confirm Principal’s consent.');
      return;
    }
    if (signatureController.isEmpty) {
      showCustomSnackBar(message: 'Please add Principal’s signature.');
      return;
    }
    if (schoolGenderType == null || schoolGenderType!.isEmpty) {
      showCustomSnackBar(message: 'Please select school gender type.');
      return;
    }
    if (weekendWorkAllowed == null || weekendWorkAllowed!.isEmpty) {
      showCustomSnackBar(
        message: 'Please select if work on weekends is allowed.',
      );
      return;
    }
    if (electricianAvailability == null || electricianAvailability!.isEmpty) {
      showCustomSnackBar(message: 'Please select electrician availability.');
      return;
    }
    if (selectedDays.isEmpty) {
      showCustomSnackBar(message: 'Please select school days.');
      return;
    }
    if (selectedStartTime == null || selectedCloseTime == null) {
      showCustomSnackBar(message: 'Please select school timings.');
      return;
    }
    final numClassrooms = classroomsController.text.trim();
    if (numClassrooms.isEmpty ||
        int.tryParse(numClassrooms) == null ||
        int.parse(numClassrooms) <= 0) {
      showCustomSnackBar(message: 'Please enter a valid number of classrooms.');
      return;
    }
    if (electricianAvailability == "Yes" &&
        electricianContactController.text.trim().isEmpty) {
      showCustomSnackBar(message: 'Please enter electrician contact.');
      return;
    }
    if (primaryNameController.text.trim().isEmpty ||
        primaryPhoneController.text.trim().isEmpty) {
      showCustomSnackBar(message: 'Please enter primary contact details.');
      return;
    }

    // Convert signature to bytes
    final signatureImage = await signatureController.toPngBytes();
    if (signatureImage == null) {
      showCustomSnackBar(message: 'Error capturing signature.');
      return;
    }
    await saveSignatureToTemp(signatureImage);
    CustomLogger.p(signatureImg?.path);

    // Prepare POST Data
    final formData = {
      "SchoolId": widget.schoolData["schoolId"].toString(),
      "PlanId": widget.schoolData["planId"].toString(),
      "ProjectCode": widget.schoolData["projectCode"].toString(),
      "SchoolCode": widget.schoolData["schoolCode"].toString(),
      // --- Section B: School Details ---
      "SchoolMedium": schoolLanguageController.text.trim(),
      "SchoolGenderType": schoolGenderType ?? "",
      "SchoolStartTime": selectedStartTime != null
          ? "${selectedStartTime!.hour}:${selectedStartTime!.minute}"
          : "",
      "SchoolStopTime": selectedCloseTime != null
          ? "${selectedCloseTime!.hour}:${selectedCloseTime!.minute}"
          : "",
      "Schooldays": selectedDays.join(","),
      "WorkingONWeekend": weekendWorkAllowed ?? "",
      "WorkHoursPermitted": workingHoursController.text.trim(),
      "SchoolHolidayDetails": schoolHolidayController.text.trim(),
      "NumberOfClassRoomToCovered": classroomsController.text.trim(),
      "ClassroomAdjusmentsTeamSchedule": adjustmentsController.text.trim(),
      "AvailabilitySchoolElectricial": electricianAvailability ?? "",
      "ElectricianContact": electricianContactController.text.trim(),
      "PrimaryContactPersonName": primaryNameController.text.trim(),
      "PhoneNumber": primaryPhoneController.text.trim(),
      "SecurityGuard": nightShiftGuard ?? "",
      "DayShiftGuardNumber": dayShiftGuardPhoneController.text.trim(),
      "NightShiftGuardNumber": nightShiftGuardPhoneController.text.trim(),
      "PrincipalName": principalNameController.text.trim(),
      "IsConsent": principalConsent ? "1" : "0",
      "Date": selectedDate.toIso8601String(),
      "CreatedBy": userID,
    };

    CustomLogger.pP(formData);
    await ref
        .read(projectProvider.notifier)
        .uploadConsent(
          signaturePath: signatureImg?.path ?? "",
          formData: formData,
          schoolData: widget.schoolData,
        );
  }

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
    dateController.dispose();
    signatureController.dispose();
    super.dispose();
  }

  // ------------------- UI -------------------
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(10),
          child: Card(
            color: ColorsConst.lightYellow,
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sectionTitle("A. Product Introduction"),
                    const Text(
                      "Please read below for a brief introduction to our product and the nature of the installation work.",
                      style: TextStyle(color: ColorsConst.black, height: 1.4),
                    ),
                    divider(),

                    sectionTitle("B. School Details"),
                    customTextField(
                      "School Language / Medium *",
                      controller: schoolLanguageController,
                      required: true,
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
                      children: [
                        Expanded(
                          child: CustomButton(
                            name: selectedStartTime == null
                                ? "Pick Start Time"
                                : "Start: ${selectedStartTime!.format(context)}",
                            onTap: () => pickTime(true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            name: selectedCloseTime == null
                                ? "Pick Close Time"
                                : "Close: ${selectedCloseTime!.format(context)}",
                            onTap: () => pickTime(false),
                          ),
                        ),
                      ],
                    ),

                    label("School Days *"),
                    Wrap(
                      spacing: 8,
                      children:
                          ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
                              .map(
                                (day) => FilterChip(
                                  label: Text(day),
                                  selected: selectedDays.contains(day),
                                  onSelected: (sel) {
                                    setState(() {
                                      sel
                                          ? selectedDays.add(day)
                                          : selectedDays.remove(day);
                                    });
                                  },
                                ),
                              )
                              .toList(),
                    ),

                    customTextField(
                      "Working Hours Permitted *",
                      controller: workingHoursController,
                      required: true,
                    ),

                    label("Work on Weekends? *"),
                    Row(
                      children: ["Yes", "No"].map((opt) {
                        return Row(
                          children: [
                            Radio<String>(
                              value: opt,
                              groupValue: weekendWorkAllowed,
                              onChanged: (v) =>
                                  setState(() => weekendWorkAllowed = v),
                            ),
                            Text(opt),
                            const SizedBox(width: 20),
                          ],
                        );
                      }).toList(),
                    ),

                    customTextField(
                      "School Holiday Details *",
                      controller: schoolHolidayController,
                      required: true,
                    ),

                    divider(),
                    sectionTitle("C. Classroom Coverage Details"),
                    customTextField(
                      "Number of Classrooms *",
                      controller: classroomsController,
                      keyboardType: TextInputType.number,
                      required: true,
                    ),

                    divider(),
                    sectionTitle("D. Adjustments / Team Schedule"),
                    customTextField(
                      "Adjustments / Suggestions *",
                      controller: adjustmentsController,
                      maxLines: 3,
                      required: true,
                    ),

                    divider(),
                    sectionTitle("E. School Electrician"),
                    Row(
                      children: ["Yes", "No"].map((opt) {
                        return Row(
                          children: [
                            Radio<String>(
                              value: opt,
                              groupValue: electricianAvailability,
                              onChanged: (v) =>
                                  setState(() => electricianAvailability = v),
                            ),
                            Text(opt),
                            const SizedBox(width: 20),
                          ],
                        );
                      }).toList(),
                    ),
                    if (electricianAvailability == "Yes")
                      customTextField(
                        "Electrician Contact *",
                        controller: electricianContactController,
                        required: true,
                      ),

                    divider(),
                    sectionTitle("F. Contact Person"),
                    customTextField(
                      "Primary Contact Name *",
                      controller: primaryNameController,
                      required: true,
                    ),
                    customTextField(
                      "Phone Number *",
                      controller: primaryPhoneController,
                      keyboardType: TextInputType.phone,
                      required: true,
                    ),

                    DropdownButtonFormField<String>(
                      value: nightShiftGuard,
                      hint: const Text("Security Guard Type"),
                      onChanged: (v) => setState(() => nightShiftGuard = v),
                      items: ["Day Shift", "Night Shift"]
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                    ),

                    customTextField(
                      "Day Guard Phone",
                      controller: dayShiftGuardPhoneController,
                      keyboardType: TextInputType.phone,
                      required: false,
                    ),
                    customTextField(
                      "Night Guard Phone",
                      controller: nightShiftGuardPhoneController,
                      keyboardType: TextInputType.phone,
                      required: false,
                    ),

                    divider(),
                    sectionTitle("G. Principal’s Consent"),
                    CheckboxListTile(
                      value: principalConsent,
                      onChanged: (v) => setState(() => principalConsent = v!),
                      title: const Text(
                        "I, the principal, have verified the above information and provide my consent.",
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    customTextField(
                      "Principal Name *",
                      controller: principalNameController,
                      required: true,
                    ),

                    label("Signature (below):"),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: ColorsConst.iconGrey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Signature(
                          height: 120,
                          controller: signatureController,
                          backgroundColor: ColorsConst.white,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        signatureController.clear();
                        signatureImg = null;
                      },
                      child: const Text("Clear Signature"),
                    ),

                    TextFormField(
                      readOnly: true,
                      controller: dateController,
                      decoration: InputDecoration(
                        labelText: "Date *",
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: pickDate,
                        ),
                      ),
                      validator: (value) => value?.isEmpty ?? true
                          ? 'Please select a date.'
                          : null,
                    ),

                    const SizedBox(height: 20),
                    Center(
                      child: CustomButton(
                        disable:
                            ref.watch(projectProvider).status ==
                            ApiStatus.loading,
                        name: "Submit Form",
                        onTap: submitForm,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Helpers ---
  Widget sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(top: 15, bottom: 5),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        color: ColorsConst.black,
      ),
    ),
  );

  Widget label(String text) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 4),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        color: ColorsConst.black,
      ),
    ),
  );

  Widget divider() => const Divider(height: 25, thickness: 1);

  Widget customTextField(
    String labelText, {
    TextEditingController? controller,
    int maxLines = 1,
    TextInputType? keyboardType,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: labelText),
        validator: required
            ? (val) => val == null || val.isEmpty ? 'Required' : null
            : null,
      ),
    );
  }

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
            ),
          )
          .toList(),
    );
  }
}
