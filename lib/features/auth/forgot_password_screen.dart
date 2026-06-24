import 'package:flax/features/auth/provider/forgot_password_provider.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/widgets/buttons/button.dart';
import 'package:flax/widgets/text_fields.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ForgotPasswordProvider(),
      child: Consumer<ForgotPasswordProvider>(
        builder: (context, provider, child) {
          return PopScope(
            canPop: provider.currentStep == ForgotPasswordStep.phoneInput,
            onPopInvoked: (didPop) {
              if (didPop) return;
              provider.goBackStep(context);
            },
            child: Scaffold(
              backgroundColor: Colors.white,
              appBar: AppBar(
                elevation: 0,
                scrolledUnderElevation: 0,
                backgroundColor: Colors.white,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: primaryDarkColor),
                  onPressed: () {
                    if (provider.currentStep == ForgotPasswordStep.phoneInput) {
                      Navigator.pop(context);
                    } else {
                      provider.goBackStep(context);
                    }
                  },
                ),
              ),
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(provider.currentStep),
                    const SizedBox(height: 32),

                    // Dynamic Body based on Step
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _buildBodyForStep(context, provider),
                      ),
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: SafeArea(child: Padding(
                padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    bottom: 16 + MediaQuery.of(context).viewInsets.bottom
                ),
                child: _buildBottomButton(context, provider),
              ),)
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(ForgotPasswordStep step) {
    String title = "";
    String sub = "";

    switch (step) {
      case ForgotPasswordStep.phoneInput:
        title = "Forgot Password?";
        sub = "Enter your registered mobile number. We'll send you an OTP to verify your identity.";
        break;
      case ForgotPasswordStep.otpInput:
        title = "Verify OTP";
        sub = "Enter the 6-digit code sent to your mobile number.";
        break;
      case ForgotPasswordStep.passwordReset:
        title = "Reset Password";
        sub = "Create a new secure password for your account.";
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Colors.black87,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          sub,
          style: TextStyle(
            fontSize: 15,
            height: 1.4,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildBodyForStep(BuildContext context, ForgotPasswordProvider provider) {
    switch (provider.currentStep) {
      case ForgotPasswordStep.phoneInput:
        return Column(
          key: const ValueKey(1),
          children: [
            TextFieldForm(
              controller: provider.phoneController,
              title: "Mobile Number",
              focusNode: provider.phoneFocus,
              isEditable: !provider.isLoading,
              prefixIcon: const Icon(Icons.phone_outlined),
              hintText: "10-digit number",
              onlyNum: true,
              fieldError: provider.phoneError,
              onChanged: (_) => provider.onInputChanged(),
            ),
          ],
        );

      case ForgotPasswordStep.otpInput:
        return Column(
          key: const ValueKey(2),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFieldForm(
              controller: provider.otpController,
              title: "Enter OTP",
              focusNode: provider.otpFocus,
              isEditable: !provider.isLoading,
              hintText: "######",
              onlyNum: true,
              maxLines: 1,
              fieldError: provider.otpError,
              onChanged: (_) => provider.onInputChanged(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text("Didn't receive code? "),
                if (provider.isResendActive)
                  Pressable(
                    onTap: () => provider.resendOtp(context),
                    child: const Text("Resend OTP", style: TextStyle(color: primaryDarkColor, fontWeight: FontWeight.bold)),
                  )
                else
                  Text("Resend in ${provider.countdown}s", style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            )
          ],
        );

      case ForgotPasswordStep.passwordReset:
        return Column(
          key: const ValueKey(3),
          children: [
            TextFieldForm(
              controller: provider.passwordController,
              title: "New Password",
              focusNode: provider.passwordFocus,
              isEditable: !provider.isLoading,
              obscureText: provider.hidePassword,
              prefixIcon: const Icon(CupertinoIcons.padlock),
              suffixIcon: IconButton(
                onPressed: provider.togglePasswordVisibility,
                icon: Icon(provider.hidePassword ? CupertinoIcons.eye_slash : CupertinoIcons.eye),
              ),
              onChanged: (_) => provider.onInputChanged(),
            ),
            const SizedBox(height: 16),
            TextFieldForm(
              controller: provider.confirmPasswordController,
              title: "Confirm Password",
              isEditable: !provider.isLoading,
              obscureText: provider.hidePassword,
              prefixIcon: const Icon(CupertinoIcons.padlock_solid),
              fieldError: provider.passwordError,
              onChanged: (_) => provider.onInputChanged(),
              focusNode: provider.confirmPasswordFocus,
            ),
          ],
        );
    }
  }

  Widget _buildBottomButton(BuildContext context, ForgotPasswordProvider provider) {
    String text = "Next";
    VoidCallback? action;

    switch (provider.currentStep) {
      case ForgotPasswordStep.phoneInput:
        text = "Send OTP";
        action = () => provider.verifyPhoneAndSendOtp(context);
        break;
      case ForgotPasswordStep.otpInput:
        text = "Verify & Proceed";
        action = () => provider.verifyOtpAndProceed(context);
        break;
      case ForgotPasswordStep.passwordReset:
        text = "Update Password";
        action = () => provider.updatePassword(context);
        break;
    }

    return SizedBox(
      height: 56,
      width: double.infinity,
      child: FlaxButton(
        onPressed: provider.isLoading ? () {} : action,
        isLoading: provider.isLoading,
        variant: ButtonVariant.themed,
        type: ButtonType.filled,
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }
}