import 'package:flax/features/profile/provider/edit_profile_provider.dart';
import 'package:flax/models/seller_model.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/widgets/buttons/button.dart';
import 'package:flax/widgets/text_fields.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

class EditProfileScreen extends StatelessWidget {
  final Seller seller;
  const EditProfileScreen({super.key, required this.seller});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => EditProfileProvider()..init(seller),
      child: Scaffold(
        backgroundColor: primaryScaffoldColor,
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.transparent,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  primaryColor.withOpacity(0.5),
                  primaryColor.withOpacity(0.001),
                ],
              ),
            ),
          ),
          title: const Text(
            "Edit Profile",
            style: TextStyle(color: primaryDarkColor, fontWeight: FontWeight.bold),
          ),
          leading: IconButton(
            icon: const Icon(FontAwesomeIcons.chevronLeft, color: primaryDarkColor),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Consumer<EditProfileProvider>(
          builder: (context, provider, child) {
            return SafeArea(child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader("Account Details"),
                  const SizedBox(height: 16),
                  TextFieldForm(
                    controller: provider.nameController,
                    focusNode: provider.nameFocusNode,
                    title: "Full Name",
                    isEditable: !provider.isLoading,
                    fieldError: provider.nameError,
                    prefixIcon: Icon(FontAwesomeIcons.user , color: Colors.grey.shade500),
                  ),
                  // const SizedBox(height: 12),
                  // TextFieldForm(
                  //     controller: provider.emailController,
                  //     focusNode: provider.emailFocusNode,
                  //     title: "Email Address",
                  //     isEditable: false,
                  //     prefixIcon: Icon(Icons.email_outlined, color: Colors.grey.shade500),
                  //     suffixIcon: Pressable(
                  //
                  //       child: Icon(CupertinoIcons.arrow_up_right_circle, size: 16, color: Colors.grey),)
                  // ),
                  const SizedBox(height: 16),
                  TextFieldForm(
                      controller: provider.phoneController,
                      focusNode: provider.phoneFocusNode,
                      title: "Mobile No",
                      isEditable: false,
                      prefixIcon: Icon(FontAwesomeIcons.phone, color: Colors.grey.shade500),
                      suffixIcon: Pressable(
                        onTap: () => _showEnterPhoneSheet(context),
                        child: Icon(FontAwesomeIcons.edit, size: 16, color: Colors.grey),)
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      FlaxButton(
                          onPressed: () => _showEnterPhoneSheet(context),
                          variant: ButtonVariant.neutral,
                          size: ButtonSize.nano,
                          child: Text("Change Number"))
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFieldForm(
                    controller: provider.businessIdController,
                    focusNode: provider.businessIdFocusNode,
                    title: "Store ID",
                    isEditable: false,
                    prefixIcon: Icon(FontAwesomeIcons.store, color: Colors.grey.shade500),
                    suffixIcon: const Icon(FontAwesomeIcons.lock, color: Colors.grey),
                  ),
                  // const SizedBox(height: 16),
                  // TextFieldForm(
                  //   controller: provider.verificationController,
                  //   focusNode: provider.verificationFocusNode,
                  //   title: "Verification Status",
                  //   isEditable: false,
                  //   prefixIcon: Icon(Icons.verified_user,size: 20, color: Colors.grey.shade500),
                  //   suffixIcon: const Icon(FontAwesomeIcons.lock, color: Colors.grey),
                  // ),
                  const SizedBox(height: 40),
                  Row(
                    children: [Expanded(child: _buildSubmitButton(context, provider),)],
                  )
                ],
              ),
            ));
          },
        ),
      ),
    );
  }

  void _showEnterPhoneSheet(BuildContext context) {
    final provider = Provider.of<EditProfileProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => ChangeNotifierProvider.value(
        value: provider,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SafeArea(child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Consumer<EditProfileProvider>(
                builder: (context, provider, child) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Update Phone Number", style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                          Pressable(
                            onTap: () => Navigator.pop(bottomSheetContext),
                            child: const Text('Cancel', style: TextStyle(fontSize: 16, color: primaryDarkColor)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      TextFieldForm(
                        controller: provider.newPhoneController,
                        focusNode: provider.newPhoneFocusNode,
                        onChanged: provider.onNewPhoneChanged,
                        title: "New Mobile No",
                        onlyNum: true,
                        fieldError: provider.newPhoneError,
                      ),
                      const SizedBox(height: 24),
                      FlaxButton(
                        isLoading: provider.isSendingOtp,
                        onPressed: () {
                          provider.sendUpdatePhoneOtp(context, onCodeSent: () {
                            _showVerifyOtpSheet(context);
                          });
                        },
                        variant: provider.newPhoneController.text.trim().length != 10 ? ButtonVariant.neutral : ButtonVariant.themed,
                        type: provider.newPhoneController.text.trim().length != 10 ? ButtonType.outlined : ButtonType.filled,
                        child: const Text("Send OTP"),
                      ),
                    ],
                  );
                },
              ),
            ),)
          ),
        ),
      ),
    );
  }

  void _showVerifyOtpSheet(BuildContext context) {
    final provider = Provider.of<EditProfileProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => ChangeNotifierProvider.value(
        value: provider,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: PopScope(
            onPopInvoked: (didPop) {
              if (didPop) return;
              provider.cancelOtpVerification();
            },
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SafeArea(child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Consumer<EditProfileProvider>(
                  builder: (context, provider, child) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Verify OTP", style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                            Pressable(
                              onTap: () {
                                provider.cancelOtpVerification();
                                Navigator.pop(bottomSheetContext);
                              },
                              child: const Text('Cancel', style: TextStyle(fontSize: 16, color: primaryDarkColor)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text("Enter the 6-digit code sent to +91 ${provider.newPhoneController.text}"),
                        const SizedBox(height: 24),
                        TextFieldForm(
                          controller: provider.otpController,
                          focusNode: provider.otpFocusNode,
                          onChanged: (_) => provider.onOtpChanged,
                          title: "OTP",
                          onlyNum: true,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Text("Didn't receive code? "),
                            if (provider.isResendActive)
                              Pressable(
                                onTap: () => provider.sendUpdatePhoneOtp(context, onCodeSent: () {}),
                                child: const Text("Resend OTP", style: TextStyle(color: primaryDarkColor, fontWeight: FontWeight.bold)),
                              )
                            else
                              Text("Resend in ${provider.countdown}s", style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 24),
                        FlaxButton(
                          isLoading: provider.isVerifyingOtp,
                          onPressed: () => provider.verifyOtpAndUpdatePhone(context),
                          variant: provider.otpController.text.trim().length != 6 ? ButtonVariant.neutral : ButtonVariant.themed,
                          type: provider.otpController.text.trim().length != 6 ? ButtonType.outlined : ButtonType.filled,
                          child: const Text("Verify & Update"),
                        ),
                        const SizedBox(height: 32),
                      ],
                    );
                  },
                ),
              ),)
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: primaryDarkColor.withOpacity(0.7),
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        Container(width: 40, height: 2, color: secondaryColor.withOpacity(0.5)),
      ],
    );
  }

  Widget _buildSubmitButton(BuildContext context, EditProfileProvider provider) {
    return FlaxButton(
      isLoading: provider.isLoading,
      onPressed: () => provider.updateProfile(context),
      child: const Text(
        "Update Profile",
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }
}
