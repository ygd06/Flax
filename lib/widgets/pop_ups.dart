import 'package:flax/theme/colors.dart';
import 'package:flax/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'buttons/button.dart';

void guidancePopUp(
    BuildContext context, {
      required String title,
      required String body,
      required VoidCallback onProceed,
      String proceedText = "Continue",
      String cancelText = "Cancel",
    }) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        clipBehavior: Clip.antiAlias,
        backgroundColor: Colors.white,
        contentPadding: const EdgeInsets.all(16),
        actionsPadding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
        titlePadding: const EdgeInsets.only(right: 16, left: 16, top: 16),
        title: Center(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryDarkColor),
          ),
        ),
        content: Text(
          body,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: primaryTextColor, letterSpacing: 0.5),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: FlaxButton(
                  size: ButtonSize.small,
                  variant: ButtonVariant.neutral,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(cancelText),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FlaxButton(
                  size: ButtonSize.small,
                  variant: ButtonVariant.themed,
                  onPressed: () {
                    Navigator.pop(context);
                    onProceed();
                  },
                  child: Text(proceedText,textAlign: TextAlign.center,),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}

void imageActionPopUp(
  BuildContext context, {
  required String title,
  String? hintText,
  required VoidCallback onReplace,
  required VoidCallback onRemove,
  required bool allowRemove,
}) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        clipBehavior: Clip.antiAlias,
        backgroundColor: Colors.white,
        contentPadding: const EdgeInsets.all(16),
        actionsPadding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
        titlePadding: const EdgeInsets.only(right: 16, left: 16, top: 16),
        title: Center(
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryDarkColor),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hintText != null) ...[
              Text(
                hintText,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 16),
            ],
            ListTile(
              // ListTiles typically have their own padding, so we'll rely on that.
              leading: const Icon(FontAwesomeIcons.upload, color: primaryColor),
              title: const Text("Replace Image"),
              onTap: () {
                Navigator.pop(context);
                onReplace();
              },
            ),
            if (allowRemove)
              ListTile(
                leading: Icon(FontAwesomeIcons.trash, color: Colors.red.shade700),
                title: Text("Remove Image", style: TextStyle(color: Colors.red.shade700)),
                onTap: () {
                  Navigator.pop(context);
                  onRemove();
                },
              ),
          ],
        ),
        actions: [
          // Using FlaxButton for consistency with other popups' actions
          FlaxButton(
            size: ButtonSize.small,
            variant: ButtonVariant.neutral,
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
        ],
      );
    },
  );
}

void warningPopUp(BuildContext context, String title, String body) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        clipBehavior: Clip.antiAlias,
        backgroundColor: Colors.white,
        contentPadding: const EdgeInsets.all(16),
        actionsPadding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
        titlePadding: const EdgeInsets.only(right: 16, left: 16, top: 16),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [Text(title, style: subHeadingWarning)],
        ),
        content: Row(
          children: [
            SizedBox(width: 50, height: 50, child: Image.asset('assets/images/caution.png')),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                body,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: primaryTextColor, letterSpacing: 0.5),
              ),
            ),
          ],
        ),
        actions: [
          FlaxButton(
            size: ButtonSize.small,
            variant: ButtonVariant.neutral,
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Cancel"),
          ),
        ],
      );
    },
  );
}

void confirmationPopUp(BuildContext context, {required VoidCallback proceed, required String title, required String body}) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        clipBehavior: Clip.antiAlias,
        contentPadding: const EdgeInsets.all(16),
        actionsPadding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
        titlePadding: const EdgeInsets.only(right: 16, left: 16, top: 16),
        title: Center(
          child: Text(textAlign: TextAlign.center, title, style: subHeadingWarning),
        ),
        content: Row(
          children: [
            SizedBox(width: 50, height: 50, child: Image.asset('assets/images/caution.png')),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                body,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: primaryTextColor, letterSpacing: 0.5),
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: FlaxButton(
                  size: ButtonSize.small,
                  variant: ButtonVariant.danger,
                  onPressed: () {
                    Navigator.pop(context);
                    proceed();
                  },
                  child: const Text("Yes"),
                ),
              ),
              const SizedBox(width: 16),
              FlaxButton(
                size: ButtonSize.small,
                variant: ButtonVariant.neutral,
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Cancel"),
              ),
            ],
          ),
        ],
      );
    },
  );
}

void infoPopUp(BuildContext context, String title, String body) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        clipBehavior: Clip.antiAlias,
        contentPadding: const EdgeInsets.only(left: 16, top: 16, right: 16, bottom: 16),
        actionsPadding: const EdgeInsets.only(right: 16, bottom: 16, left: 16, top: 0),
        content: Row(children: [Expanded(child: Text(body))]),
        actions: [
          FlaxButton(
            size: ButtonSize.nano,
            variant: ButtonVariant.neutral,
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Close"),
          ),
        ],
      );
    },
  );
}
