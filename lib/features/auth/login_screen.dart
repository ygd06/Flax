import 'package:flax/features/auth/provider/login_provider.dart';
import 'package:flax/routes/routesPath.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/widgets/buttons/button.dart';
import 'package:flax/widgets/text_fields.dart';
import 'package:flax/widgets/widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<LoginProvider>(context);
    final size = MediaQuery.sizeOf(context);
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
                Container(
                  decoration: BoxDecoration(color: primaryDarkColor),
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CompanyLogo(),
                          const SizedBox(width: 16,),
                          Text(
                            "Flax ",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: primaryBrightLight,
                              letterSpacing: -0.5,
                            ),
                          ),
                          Expanded(child: Text(
                            "Partner Account",
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.italic,
                              color: primaryBrightLight,
                              letterSpacing: -0.5,
                            ),
                          ),)
                        ],
                      ),
                      const SizedBox(height: 16),
                      Pressable(

                        child: Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                              border: BoxBorder.all(color: primaryColor),
                              borderRadius: BorderRadius.all(Radius.circular(35))),
                          child: Pressable(
                              onTap: () => Navigator.pushNamed(context, RoutePath.signupScreen),
                              child: Padding(padding: EdgeInsets.symmetric(vertical: 4,horizontal: 24),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [Text(
                                "Create account",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: primaryBrightLight,
                                ),
                              ),const SizedBox(width: 8,),Icon(Icons.arrow_forward,size: 16 ,color: primaryBrightLight,)],),
                          ))
                        ),
                      )
                    ],
                  ),
                ),
                Padding(padding: EdgeInsetsGeometry.all(16),
                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildLabel("Phone Number"),
                    const SizedBox(height: 8),
                    TextFieldForm(
                      controller: authProvider.phoneController,
                      hintText: 'Enter your phone number',
                      isEditable: !authProvider.authenticating,
                      hint: const [Locale(AutofillHints.telephoneNumber)],
                      onlyNum: true,
                      fieldError: authProvider.phoneError,
                      onChanged: authProvider.onPhoneChanged,
                      focusNode: authProvider.phoneFocusNode,
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    const SizedBox(height: 16),
                    _buildLabel("Password"),
                    const SizedBox(height: 8),
                    TextFieldForm(
                        controller: authProvider.passwordController,
                        hintText: 'Enter your secure password',
                        isEditable: !authProvider.authenticating,
                        obscureText: authProvider.hidePassword,
                        hint: const [Locale(AutofillHints.password)],
                        fieldError: authProvider.passwordError,
                        onChanged: authProvider.onPasswordChanged,
                        focusNode: authProvider.passwordFocusNode,
                        prefixIcon: Icon(CupertinoIcons.padlock),
                        suffixIcon: IconButton(onPressed: () {
                          authProvider.togglePasswordVisibility();
                        }, icon: Icon(authProvider.hidePassword ? CupertinoIcons.eye_slash : CupertinoIcons.eye),)
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, RoutePath.forgotPasswordScreen);
                        },
                        child: Text(
                          "Trouble signing in?",
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    ],
                ),
                )
              ],
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Padding(padding: EdgeInsetsGeometry.all(16),child: Row(
        children: [Expanded(child: FlaxButton(
          onPressed: () {
            if (authProvider.authenticating) return;
            authProvider.login(context);
          },
          variant: authProvider.phoneController.text.isNotEmpty  &&  authProvider.passwordController.text.isNotEmpty ? ButtonVariant.themed : ButtonVariant.neutral,
          type:  ButtonType.filled,
          isLoading: authProvider.authenticating,
          child: const Text(
            'Login',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ))],
      ),),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }
}
