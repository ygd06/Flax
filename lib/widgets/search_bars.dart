import 'package:flax/theme/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SearchField extends StatelessWidget {
  final Function(String) onChange;

  const SearchField({super.key, required this.onChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(color: primaryGreyColor),
        borderRadius: const BorderRadius.all(Radius.circular(20)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              maxLines: 1,
              cursorColor: primaryWidgetColor,
              decoration: const InputDecoration(
                hintText: "Search",
                hintStyle: TextStyle(fontSize: 16, color: primaryGreyColor),
                fillColor: Colors.transparent,
                filled: true,
                hoverColor: Colors.transparent,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              onChanged: (value) {
                onChange(value);
              },
            ),
          ),
          const SizedBox(width: 8),
          const Icon(CupertinoIcons.search, color: primaryWidgetColor, size: 24),
        ],
      ),
    );
  }
}
