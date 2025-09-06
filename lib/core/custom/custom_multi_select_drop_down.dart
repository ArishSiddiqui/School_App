import 'package:flutter/material.dart';

class CustomMultiSelectDropdown extends StatefulWidget {
  final List<String> items;
  final String hint;
  final ValueChanged<List<String>> onSelectionChanged;

  const CustomMultiSelectDropdown({
    super.key,
    required this.items,
    required this.onSelectionChanged,
    this.hint = "Select options",
  });

  @override
  State<CustomMultiSelectDropdown> createState() =>
      _CustomMultiSelectDropdownState();
}

class _CustomMultiSelectDropdownState extends State<CustomMultiSelectDropdown> {
  List<String> _selectedItems = [];

  void _openMultiSelectDialog() async {
    final List<String>? results = await showDialog(
      context: context,
      builder: (context) {
        List<String> tempSelected = List.from(_selectedItems);

        return AlertDialog(
          title: Text(widget.hint),
          content: SingleChildScrollView(
            child: ListBody(
              children: widget.items.map((item) {
                return CheckboxListTile(
                  value: tempSelected.contains(item),
                  title: Text(item),
                  onChanged: (bool? checked) {
                    setState(() {
                      if (checked == true) {
                        tempSelected.add(item);
                      } else {
                        tempSelected.remove(item);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, _selectedItems),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, tempSelected),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );

    if (results != null) {
      setState(() {
        _selectedItems = results;
      });
      widget.onSelectionChanged(_selectedItems);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _openMultiSelectDialog,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                _selectedItems.isEmpty
                    ? widget.hint
                    : _selectedItems.join(", "),
                style: TextStyle(
                  color: _selectedItems.isEmpty ? Colors.grey : Colors.black,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}
