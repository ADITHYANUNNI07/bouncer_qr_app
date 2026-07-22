import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';
import 'dart:io';

class LoginScreen extends StatelessWidget {
  LoginScreen({Key? key}) : super(key: key) {
    _formKey = GlobalKey<FormState>();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  late final GlobalKey<FormState> _formKey;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  Future<void> _handleLogin(BuildContext context) async {
    if (_formKey.currentState?.validate() ?? false) {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.login(email, password);

      if (success && context.mounted) {
        context.pushReplacement(RoutesPath.dashboardScreen);
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.error ?? 'Login failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return ChangeNotifierProvider(
      create: (_) => PasswordVisibilityProvider(),
      child: Scaffold(
        backgroundColor: AppColors.blackColor,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: Dimens.edgeInsetsAll(Dimens.twentyFour),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Dimens.boxHeight10,
                    AppImage.asset(
                      AssetConstants.logo,
                      height: size.height * 0.2,
                    ),
                    Dimens.boxHeight24,

                    Text(
                      TranslatedStrings.welcomeBack,
                      textAlign: TextAlign.center,
                      style: Styles.white18w400.copyWith(
                        fontSize: Dimens.twentyFour,
                        fontFamily: Styles.fontFamilyNewake,
                      ),
                    ),
                    Dimens.boxHeight12,

                    Text(
                      TranslatedStrings.loginSubtitle,
                      textAlign: TextAlign.center,
                      style: Styles.white14w400.copyWith(
                        color: AppColors.colorC5C5C6,
                        fontSize: Dimens.thirteen,
                      ),
                    ),
                    Dimens.boxHeight32,

                    Platform.isAndroid
                        ? AndroidTextFormField(
                            textEditingController: _emailController,
                            hintText: TranslatedStrings.username,
                            textInputType: TextInputType.text,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return TranslatedStrings
                                    .pleaseEnterYourUsername;
                              }
                              return null;
                            },
                          )
                        : CustomTextFormField(
                            textEditingController: _emailController,
                            hintText: TranslatedStrings.username,
                            textInputType: TextInputType.text,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return TranslatedStrings
                                    .pleaseEnterYourUsername;
                              }
                              return null;
                            },
                          ),
                    Dimens.boxHeight17,

                    Consumer<PasswordVisibilityProvider>(
                      builder: (context, provider, _) => Platform.isAndroid
                          ? AndroidTextFormField(
                              textEditingController: _passwordController,
                              hintText: TranslatedStrings.password,
                              isObscure: !provider.isPasswordVisible,
                              showSuffixIcon: true,
                              suffixWidget: IconButton(
                                icon: AppImage.svg(
                                  provider.isPasswordVisible
                                      ? AssetConstants.eye
                                      : AssetConstants.closeEye,
                                  color: AppColors.colorC5C5C6,
                                  height: Dimens.twenty,
                                ),
                                onPressed: provider.togglePasswordVisibility,
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return TranslatedStrings
                                      .pleaseEnterYourPassword;
                                }
                                if (value.length < 6) {
                                  return TranslatedStrings
                                      .passwordMustBeAtLeast6Characters;
                                }
                                return null;
                              },
                            )
                          : CustomTextFormField(
                              textEditingController: _passwordController,
                              hintText: TranslatedStrings.password,
                              isObscure: !provider.isPasswordVisible,
                              showSuffixIcon: true,
                              suffixWidget: IconButton(
                                icon: AppImage.svg(
                                  provider.isPasswordVisible
                                      ? AssetConstants.eye
                                      : AssetConstants.closeEye,
                                  color: AppColors.colorC5C5C6,
                                  height: Dimens.twenty,
                                ),
                                onPressed: provider.togglePasswordVisibility,
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return TranslatedStrings
                                      .pleaseEnterYourPassword;
                                }
                                if (value.length < 6) {
                                  return TranslatedStrings
                                      .passwordMustBeAtLeast6Characters;
                                }
                                return null;
                              },
                            ),
                    ),
                    Dimens.boxHeight24,

                    Consumer<AuthProvider>(
                      builder: (context, provider, child) => CustomElevatedBtn(
                        height: Dimens.fifty,
                        width: double.infinity,
                        isLoading: provider.loading,
                        isEnabled: !provider.loading,
                        onTap: () => _handleLogin(context),
                        child: Text(
                          TranslatedStrings.login,
                          style: Styles.white16w400.copyWith(
                            color: AppColors.blackColor,
                            fontFamily: Styles.fontFamilyNewake,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
