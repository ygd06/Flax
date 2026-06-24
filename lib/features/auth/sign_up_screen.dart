import 'package:flax/features/auth/provider/sign_up_provider.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/widgets/buttons/button.dart';
import 'package:flax/widgets/text_fields.dart';
import 'package:flax/widgets/widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SignUpProvider(),
      child: Consumer<SignUpProvider>(
        builder: (context, signUpProvider, child) {
          final size = MediaQuery.of(context).size;
          return Scaffold(
            backgroundColor: Colors.white,
            resizeToAvoidBottomInset: true,
            appBar: AppBar(
              backgroundColor: primaryDarkColor,
              scrolledUnderElevation: 0,
              toolbarHeight: 0,
            ),
            body: SafeArea(
              child: SizedBox(
                height: size.height,
                width: size.width,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(context),
                      _buildForm(signUpProvider),
                      const SizedBox(height: 128,)
                    ],
                  ),
                ),
              ),
            ),
            floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
            floatingActionButton: _buildFloatingActionButton(context, signUpProvider),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: primaryDarkColor),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CompanyLogo(),
              const SizedBox(width: 16),
              Text(
                "Flax ",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: primaryBrightLight, letterSpacing: -0.5),
              ),
              Expanded(
                child: Text(
                  "Partner Account",
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w400, fontStyle: FontStyle.italic, color: primaryBrightLight, letterSpacing: -0.5),
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(border: Border.all(color: primaryColor), borderRadius: const BorderRadius.all(Radius.circular(35))),
              child:
              Pressable(
                onTap: () => Navigator.pop(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 24),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("Already have an account?", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: primaryBrightLight)),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 16, color: primaryBrightLight)
                    ],
                  ),
                ),)
          ),
        ],
      ),
    );
  }

  Widget _buildForm(SignUpProvider signUpProvider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildLabel("Full Name"),
          const SizedBox(height: 8),
          TextFieldForm(
            controller: signUpProvider.nameController,
            hintText: 'Enter your full name',
            isEditable: !signUpProvider.isLoading,
            fieldError: signUpProvider.nameError,
            onChanged: (_) => signUpProvider.onInputChanged(),
            focusNode: signUpProvider.nameFocusNode,
            prefixIcon: const Icon(Icons.person_outline),
          ),
          const SizedBox(height: 16),
          _buildLabel("Phone Number"),
          const SizedBox(height: 8),
          TextFieldForm(
            controller: signUpProvider.phoneController,
            hintText: 'Enter your 10-digit phone number',
            isEditable: !signUpProvider.isLoading,
            onlyNum: true,
            fieldError: signUpProvider.phoneError,
            onChanged: (_) => signUpProvider.onInputChanged(),
            focusNode: signUpProvider.phoneFocusNode,
            prefixIcon: const Icon(Icons.phone_outlined),
          ),
          const SizedBox(height: 16),
          _buildLabel("Password"),
          const SizedBox(height: 8),
          TextFieldForm(
            controller: signUpProvider.passwordController,
            hintText: 'Create a secure password',
            isEditable: !signUpProvider.isLoading,
            obscureText: signUpProvider.hidePassword,
            fieldError: signUpProvider.passwordError,
            onChanged: (_) => signUpProvider.onInputChanged(),
            focusNode: signUpProvider.passwordFocusNode,
            prefixIcon: const Icon(CupertinoIcons.padlock),
            suffixIcon: IconButton(
              onPressed: signUpProvider.togglePasswordVisibility,
              icon: Icon(signUpProvider.hidePassword ? CupertinoIcons.eye_slash : CupertinoIcons.eye),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFloatingActionButton(BuildContext context, SignUpProvider signUpProvider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(children: [Expanded(child: FlaxButton(
        onPressed: () {
          if (signUpProvider.isLoading) return;
          signUpProvider.sendOtp(
            context,
            onCodeSent: () => _showOtpBottomSheet(context),
          );
        },
        isLoading: signUpProvider.isLoading,
        variant: signUpProvider.nameController.text.trim() != "" &&  signUpProvider.passwordController.text.trim() != "" && signUpProvider.phoneController.text.trim() != "" ? ButtonVariant.themed : ButtonVariant.neutral,
        type: ButtonType.filled ,
        child: const Text('Send OTP', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
      ),)],)
    ); 
  }

  void _showOtpBottomSheet(BuildContext context) {
    final signUpProvider = Provider.of<SignUpProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => ChangeNotifierProvider.value(
        value: signUpProvider,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: PopScope(
            onPopInvoked: (didPop) {
              if (didPop) return;
              signUpProvider.cancelOtpVerification();
            },
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child:
              Consumer<SignUpProvider>(
                builder: (context, provider, child) {
                  return SafeArea(child: SingleChildScrollView(
                    physics: BouncingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Verify Phone Number',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Pressable(
                                onTap: () {
                                  signUpProvider.cancelOtpVerification();
                                  Navigator.pop(context);
                                },
                                child: const Text('Cancel', style: TextStyle(fontSize: 16, color: primaryDarkColor)),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Enter the 6-digit code sent to +91 ${provider.phoneController.text}',
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(height: 16),
                              TextFieldForm(
                                controller: provider.otpController,
                                focusNode: provider.otpFocusNode,
                                hintText: 'Enter OTP',
                                onChanged: provider.onOtpChanged,
                                fieldError: provider.otpError,
                                isEditable: !provider.isVerifyingOtp,
                                maxLines: 1,
                                onlyNum: true,
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Text("Didn't receive code? "),
                                  if (provider.isResendActive)
                                    Pressable(
                                      onTap: () => provider.sendOtp(context, onCodeSent: () {}),
                                      child: const Text("Resend OTP", style: TextStyle(color: primaryDarkColor, fontWeight: FontWeight.bold)),
                                    )
                                  else
                                    Text("Resend in ${provider.countdown}s", style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              )
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        Row(
                          children: [
                            const SizedBox(width: 16),
                            Expanded(
                              child: FlaxButton(
                                onPressed: () {
                                  if (provider.isVerifyingOtp) return;
                                  provider.verifyOtpAndSignUp(context);
                                },
                                isLoading: provider.isVerifyingOtp,
                                variant: provider.otpController.text.trim().length == 6 ? ButtonVariant.themed : ButtonVariant.neutral,
                                type: ButtonType.filled,
                                child: const Text('Verify & Create Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                              ),
                            ),
                            const SizedBox(width: 16)
                          ],
                        ),
                        const SizedBox(height: 32)
                      ],
                    ),
                  ));
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87));
  }
}
