import 'package:flutter/material.dart';

import '../../../../../config/navigation/navigator.dart';
import '../../../../../core/const/color_const.dart';
import '../../../../../core/custom/custom.dart';

class AddObjectForm extends StatefulWidget {
  const AddObjectForm({super.key});

  @override
  State<AddObjectForm> createState() => _AddObjectFormState();
}

class _AddObjectFormState extends State<AddObjectForm> {
  final List<String> objects = ["Door", "Window", "Beam", "Other"];
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: ColorsConst.primary,
                ),
                onPressed: () {},
                child: const Text(
                  "Save",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                onPressed: () => Head.back(),
                icon: const Icon(
                  Icons.close_rounded,
                  color: ColorsConst.iconGrey,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              CustomDropDownFormField(
                label: "Object Type",
                items: objects
                    .map<DropdownMenuItem<String>>(
                      (o) => DropdownMenuItem(child: Text(o)),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16.0),
            ],
          ),
        ),
      ],
    );
  }
}
