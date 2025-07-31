import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../const/color_const.dart';

class CustomOtpField extends StatefulWidget {
  final void Function(String value)? onFilled;
  final void Function(String value)? onChanged;
  final int otpLength;
  final bool hasError;
  final bool readOnly;
  final bool? autofocus;
  final String? initialValue;
  final TextEditingController? controller;
  final Color? borderColor;

  const CustomOtpField({
    this.initialValue,
    this.onFilled,
    this.onChanged,
    this.otpLength = 4,
    this.hasError = false,
    this.readOnly = false,
    this.autofocus,
    this.borderColor,
    this.controller,
    super.key,
  });

  @override
  State<CustomOtpField> createState() => _CustomOtpFieldState();
}

class _CustomOtpFieldState extends State<CustomOtpField> {
  final List<TextEditingController> controllers = [];
  final List<FocusNode> focusNodes = [];
  late final OutlineInputBorder outlineBorder;
  String otpValue = "";

  @override
  void initState() {
    super.initState();
    outlineBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.0),
      borderSide: BorderSide(
        color: widget.hasError
            ? ColorsConst.warningRed
            : widget.borderColor ?? ColorsConst.borderGrey,
      ),
    );
    // print("Initial value: ${widget.initialValue}");
    // Initialize controllers and focus nodes
    for (int i = 0; i < widget.otpLength; i++) {
      controllers.add(TextEditingController());
      focusNodes.add(FocusNode());
    }
    if (widget.initialValue != null && widget.initialValue!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (int i = 0; i < widget.otpLength; i++) {
          _onCustomOtpFieldChanged(widget.initialValue![i], i);
        }
      });
    }
    widget.controller?.addListener(() {
      for (int i = 0; i < widget.otpLength; i++) {
        try {
          final String otpValue = widget.controller!.text[i];
          // controllers[i].text = widget.controller!.text[i];
          _onCustomOtpFieldChanged(otpValue, i);
        } on RangeError catch (_) {
          controllers[i].text = "";
        }
      }
    });
  }

  @override
  void dispose() {
    // Dispose controllers and focus nodes
    for (var controller in controllers) {
      controller.dispose();
    }
    for (var focusNode in focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _onCustomOtpFieldChanged(String value, int index) {
    if (value.isNotEmpty) {
      controllers[index].text = value[value.length - 1];
      if (controllers.every((c) => c.text.isNotEmpty)) {
        focusNodes[index].unfocus();
        otpValue = "";
        for (TextEditingController x in controllers) {
          otpValue += x.text;
        }
        widget.onFilled == null ? null : widget.onFilled!(otpValue);
      } else {
        FocusScope.of(context).requestFocus(focusNodes[index + 1]);
      }
    } else {
      if (index > 0) {
        FocusScope.of(context).requestFocus(focusNodes[index - 1]);
        controllers[index].clear();
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(widget.otpLength, (index) {
        return Flexible(
          child: Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: SizedBox(
              width: 64,
              // height: 64,
              child: TextFormField(
                autofocus: widget.autofocus ?? false,
                contextMenuBuilder: (context, editableTextState) {
                  return AdaptiveTextSelectionToolbar.editable(
                    anchors: editableTextState.contextMenuAnchors,
                    clipboardStatus: ClipboardStatus.pasteable,
                    onCopy: () => editableTextState.copySelection(
                      SelectionChangedCause.toolbar,
                    ),
                    onCut: () => editableTextState.cutSelection(
                      SelectionChangedCause.toolbar,
                    ),
                    onPaste: () async {
                      // editableTextState
                      //     .pasteText(SelectionChangedCause.toolbar);
                      final ClipboardData? data = await Clipboard.getData(
                        Clipboard.kTextPlain,
                      );
                      if (data == null ||
                          data.text == null ||
                          data.text!.isEmpty) {
                        return;
                      } else if (data.text!.length < widget.otpLength) {
                        return;
                      } else {
                        for (int i = 0; i < widget.otpLength; i++) {
                          controllers[i].text = data.text![i];
                        }
                        if (context.mounted) {
                          FocusScope.of(context).unfocus();
                        }
                      }
                    },
                    onSelectAll: () => editableTextState.selectAll(
                      SelectionChangedCause.toolbar,
                    ),
                    onLiveTextInput: null,
                    onLookUp: null,
                    onSearchWeb: null,
                    onShare: null,
                  );
                },
                cursorHeight: 30,
                readOnly: widget.readOnly,
                controller: controllers[index],
                focusNode: focusNodes[index],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                // maxLength: 1,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                style: const TextStyle(
                  fontSize: 36.0,
                  fontWeight: FontWeight.w500,
                  color: ColorsConst.primary,
                ),

                decoration: InputDecoration(
                  // hintText: "_",
                  contentPadding: const EdgeInsets.symmetric(vertical: 6.0),
                  filled: true,
                  fillColor: ColorsConst.white,
                  counterText: "",
                  border: outlineBorder,
                  enabledBorder: outlineBorder,
                  focusedBorder: outlineBorder,
                  disabledBorder: outlineBorder,
                ),
                onChanged: (value) {
                  String data = "";
                  for (TextEditingController x in controllers) {
                    data += x.text;
                  }
                  if (widget.onChanged != null) {
                    widget.onChanged!(data);
                  }
                  return _onCustomOtpFieldChanged(value, index);
                },
              ),
            ),
          ),
        );
      }),
    );
  }
}
