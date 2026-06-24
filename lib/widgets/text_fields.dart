import 'package:flax/theme/colors.dart';
import 'package:flax/theme/theme.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class DropDownTextField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final List<String> options;
  final Function(String)? onChanged;
  final String? fieldError;
  final String? title;
  final bool borders;
  final bool padding;

  const DropDownTextField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.options,
    this.borders = true,
    this.padding = true,
    this.onChanged,
    this.fieldError,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        value: controller.text.isEmpty ? null : controller.text,
        borderRadius: const BorderRadius.all(Radius.circular(12)),

        onChanged: (newValue) {
          if (newValue != null) {
            controller.text = newValue;
            onChanged?.call(newValue);
          }
        },

        items: options.map((option) {
          return DropdownMenuItem<String>(
            value: option,
            child: Text(
              option,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),

        decoration: InputDecoration(
            labelText: title,
            errorText: fieldError,
            labelStyle: textInfoStyle,
            enabledBorder: borders
                ? OutlineInputBorder(
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide(
                color: focusNode.hasFocus
                    ? secondaryColor
                    : primaryGreyColor,
                width: 0.5,
              ),
            )
                : InputBorder.none,
            focusedBorder: borders
                ? OutlineInputBorder(
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              borderSide:
              const BorderSide(color: secondaryColor, width: 0.5),
            )
                : InputBorder.none,
            errorBorder: borders
                ? const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide:
              BorderSide(color: primaryErrorColor, width: 0.5),
            )
                : InputBorder.none,
            focusedErrorBorder: borders
                ? const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide:
              BorderSide(color: primaryErrorColor, width: 0.5),
            )
                : InputBorder.none,
            contentPadding: padding
                ? const EdgeInsets.symmetric(horizontal: 12, vertical: 12)
                : EdgeInsets.zero,
            suffixIcon: const Padding(padding: EdgeInsets.only(right: 12),child: Icon(Icons.arrow_drop_down),)
        ),

        style: textInfoStyle,
      ),
    );
  }
}

class TextFieldForm extends StatelessWidget {
  final TextEditingController controller;
  final String? title;
  final FocusNode focusNode;
  final bool isEditable;
  final bool obscureText;
  final List<TextInputFormatter>? inputFormatters;
  final Function(String)? onChanged;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? fieldError;
  final int? maxLines;
  final bool onlyNum;
  final List<Locale>? hint;
  final bool borders;
  final bool padding;
  final String? hintText;
  final int? maxLength;

  const TextFieldForm({
    super.key,
    required this.controller,
    this.title,
    required this.focusNode,
    this.isEditable = true,
    this.obscureText = false,
    this.onChanged,
    this.hint,
    this.inputFormatters,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.onlyNum = false,
    this.borders = true,
    this.padding = true,
    this.fieldError,
    this.hintText,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      focusNode: focusNode,
      readOnly: !isEditable,
      obscureText: obscureText,
      onChanged: onChanged,
      keyboardType: onlyNum ? TextInputType.number : null,
      inputFormatters: inputFormatters,
      cursorColor: primaryDarkColor,
      cursorErrorColor: primaryErrorColor,
      cursorWidth: 0.6,
      hintLocales: hint,
      decoration: InputDecoration(
        enabledBorder: borders
            ? OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(
              color: focusNode.hasFocus ? secondaryColor : primaryGreyColor,
              width: 0.5),
        )
            : const OutlineInputBorder(borderSide: BorderSide.none),
        focusedBorder: borders
            ? OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: secondaryColor, width: 0.5),
        )
            : const OutlineInputBorder(borderSide: BorderSide.none),
        errorBorder: borders
            ? OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: primaryErrorColor, width: 0.5),
        )
            : const OutlineInputBorder(borderSide: BorderSide.none),
        focusedErrorBorder: borders
            ? const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: primaryErrorColor, width: 0.5),
        )
            : const OutlineInputBorder(borderSide: BorderSide.none),
        disabledBorder: InputBorder.none,
        hintText: hintText,
        contentPadding:
        padding ? const EdgeInsets.all(12) : const EdgeInsets.all(0),
        errorText: fieldError,
        fillColor: primaryBrightLight,
        filled: true,
        labelText: title,
        suffixIcon: suffixIcon,
        prefixIcon: prefixIcon,
        errorStyle: textInfoErrorStyle,
        hintStyle: textInfoStyle.copyWith(color: lighterTextColor),
        labelStyle: textInfoStyle,
      ),
      style: textInfoStyle,
    );
  }
}

class DateField extends StatelessWidget {
  final TextEditingController controller;
  final bool isEditable;
  final String title;
  final bool upperLimit;
  final bool hasBorders;
  final Function(int selectedEpoch) onDateChanged;

  const DateField({
    super.key,
    required this.controller,
    required this.isEditable,
    required this.onDateChanged,
    this.title = "",
    this.upperLimit = true,
    this.hasBorders = true,
  });

  Future<void> _showDatePicker(BuildContext context) async {
    DateTime initialDate = DateTime.now();
    if (controller.text.isNotEmpty) {
      try {
        int epoch = int.parse(controller.text);
        initialDate = DateTime.fromMillisecondsSinceEpoch(epoch * 1000);
      } catch (e) {
        print('Invalid epoch format: $e');
      }
    }

    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: upperLimit ? DateTime.now() : DateTime.utc(2050),
      builder: (BuildContext context, Widget? child) {

        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                  foregroundColor: primaryDarkColor,
                  textStyle: TextStyle(fontSize: 16,fontWeight: FontWeight.bold)
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null) {
      controller.text = (selectedDate.millisecondsSinceEpoch ~/ 1000).toString();
      onDateChanged((selectedDate.millisecondsSinceEpoch ~/ 1000));
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayDate = controller.text.isNotEmpty
        ? DateFormat('dd MMMM yyyy').format(
      DateTime.fromMillisecondsSinceEpoch(int.parse(controller.text) * 1000),
    )
        : 'Select Date';

    return Pressable(
      onTap: isEditable ? () => _showDatePicker(context) : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if(title != "")...[
            Text(
              title,
              style: textInfoStyle,
            ),
            const SizedBox(
              width: 8,
            ),
          ],
          const Icon(
            CupertinoIcons.calendar_today,
            color: Colors.grey,
          ),
          const SizedBox(
            width: 8,
          ),
          Expanded(child: Container(
            padding: hasBorders ? const EdgeInsets.symmetric(horizontal: 8, vertical: 6):null,
            decoration: BoxDecoration(
              border: hasBorders ? Border.all(
                color: isEditable ? Colors.grey : Colors.transparent,
              ):null,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              displayDate,
              style: textInfoStyle.copyWith(fontSize: 14),
            ),
          ),)
        ],
      ),
    );
  }
}