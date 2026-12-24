import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/base_state.dart';
import 'package:k3h_erp_app/core/models/user.model.dart';
import 'package:k3h_erp_app/features/login/presentation/cubit/login_cubit.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/app_assets.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/utils/input_validator.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/custom_click_to_contact_widget.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late LoginCubit _loginCubit;
  late GlobalKey<FormState> _loginFormKey;
  late final TextEditingController _mobileNumberC, _otpC;

  late FocusNode _mobileFocus;
  late FocusNode _otpFocus;

  late UserModel userModel;

  late final ValueNotifier<bool> _obscureOtpNotifier;
  @override
  void initState() {
    super.initState();
    _loginCubit = context.read<LoginCubit>();
    _loginFormKey = GlobalKey<FormState>();
    _mobileNumberC = TextEditingController();
    _obscureOtpNotifier = ValueNotifier(true);
    _otpC = TextEditingController();
    _mobileFocus = FocusNode();
    _otpFocus = FocusNode();
    _loginCubit.resetState();
  }

  @override
  void dispose() {
    _mobileNumberC.dispose();
    _otpC.dispose();
    _mobileFocus.dispose();
    _otpFocus.dispose();
    _obscureOtpNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: BlocBuilder<LoginCubit, LoginState>(
              builder: (context, state) {
                final isMpin = state.message.trim().toLowerCase().contains(
                  'mpin',
                );

                return ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 15),
                      padding: EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: AppColor.white,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            offset: Offset(0, -2),
                            blurRadius: 40,
                            color: AppColor.black10,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!state.isSendOtp) ...[
                            _buildWelcomeHeader(),
                          ] else ...[
                            _buildVerificationHeader(
                              title: isMpin ? "Verify MPIN" : "Verify OTP",
                              showLogo: true,
                            ),
                          ],
                          SizedBox(height: 24),

                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20.0,
                            ),
                            child: Form(
                              key: _loginFormKey,
                              child: BlocListener<LoginCubit, LoginState>(
                                listenWhen:
                                    (previous, current) =>
                                        previous.isSendOtp != current.isSendOtp,
                                listener: (context, state) {
                                  if (state.isSendOtp) {
                                    WidgetsBinding.instance
                                        .addPostFrameCallback((_) {
                                          if (mounted) {
                                            _otpFocus.requestFocus();
                                          }
                                        });
                                  }
                                },
                                child: BlocBuilder<LoginCubit, LoginState>(
                                  buildWhen:
                                      (previous, current) =>
                                          current.stateType ==
                                          StateType.sendOTP,
                                  builder: (context, state) {
                                    return Column(
                                      children: [
                                        // MOBIlE FIELD
                                        CustomTextField(
                                          focusNode: _mobileFocus,
                                          title: "Mobile Number",
                                          hint: "Enter Mobile Number",
                                          readOnly: state.isSendOtp,
                                          prefixType:
                                              CustomTextFieldPrefix.mobile,
                                          inputFormatterList:
                                              InputValidator.digit(10),
                                          keyboardType: TextInputType.phone,
                                          textController: _mobileNumberC,
                                          validator: (value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                              return "Mobile number is required.";
                                            } else if (!isValidMobileNumber(
                                              value,
                                            )) {
                                              return "Mobile number is invalid";
                                            }
                                            return null;
                                          },
                                          onSubmitFunction: (value) {
                                            if (_loginFormKey.currentState!
                                                .validate()) {
                                              _loginCubit.sendOTP(
                                                context,
                                                _mobileNumberC.text,
                                              );
                                            }
                                          },
                                        ),

                                        // OTP FIELD
                                        if (state.message.isNotEmpty)
                                          ValueListenableBuilder(
                                            valueListenable:
                                                _obscureOtpNotifier,
                                            builder: (
                                              context,
                                              isObscure,
                                              child,
                                            ) {
                                              return CustomTextField(
                                                obscureText: isObscure,
                                                focusNode: _otpFocus,
                                                readOnly: !state.isSendOtp,
                                                inputFormatterList:
                                                    InputValidator.digit(4),
                                                keyboardType:
                                                    TextInputType.number,
                                                title:
                                                    state.message
                                                            .trim()
                                                            .toLowerCase()
                                                            .contains('mpin')
                                                        ? "MPIN"
                                                        : "OTP",
                                                hint: "- - - -",
                                                textController: _otpC,
                                                prefixWidget: Icon(
                                                  LucideIcons.key,
                                                  size: 20.sp,
                                                  color: AppColor.grey,
                                                ),
                                                suffixWidget: GestureDetector(
                                                  onTap: () {
                                                    _obscureOtpNotifier.value =
                                                        !_obscureOtpNotifier
                                                            .value;
                                                  },
                                                  child: Icon(
                                                    isObscure
                                                        ? LucideIcons.eyeClosed
                                                        : LucideIcons.eye,
                                                    size: 20.sp,
                                                    color: AppColor.grey,
                                                  ),
                                                ),
                                                onSubmitFunction: (value) {
                                                  FocusScope.of(
                                                    context,
                                                  ).unfocus();
                                                  _loginCubit.validateOtp(
                                                    context,
                                                    _mobileNumberC.text,
                                                    value,
                                                    state.message
                                                            .trim()
                                                            .toLowerCase()
                                                            .contains('mpin')
                                                        ? "mpin"
                                                        : "otp",
                                                  );
                                                },
                                                validator: (value) {
                                                  final isMpin = state.message
                                                      .trim()
                                                      .toLowerCase()
                                                      .contains('mpin');

                                                  if (value == null ||
                                                      value.trim().isEmpty) {
                                                    return isMpin
                                                        ? "MPIN is required"
                                                        : "OTP is required.";
                                                  }

                                                  return null;
                                                },
                                              );
                                            },
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          verticalSpacing(),
                          Align(
                            alignment: Alignment.center,
                            child: BlocBuilder<LoginCubit, LoginState>(
                              builder: (context, state) {
                                return Column(
                                  children: [
                                    Container(
                                      height: 30,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      child: CustomButton(
                                        text:
                                            !state.isSendOtp
                                                ? "Send OTP"
                                                : state.message
                                                    .trim()
                                                    .toLowerCase()
                                                    .contains('mpin')
                                                ? "Verify MPIN"
                                                : "Verify OTP",
                                        // isDisable: state.isSendOtp,
                                        elevation: 0,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 40.0,
                                        ),
                                        onPressed: () {
                                          if (!_loginFormKey.currentState!
                                              .validate()) {
                                            return;
                                          }

                                          if (!state.isSendOtp) {
                                            final mobileNumber =
                                                _mobileNumberC.text;

                                            _loginCubit.sendOTP(
                                              context,
                                              mobileNumber,
                                            );
                                          } else {
                                            final isMpin = state.message
                                                .trim()
                                                .toLowerCase()
                                                .contains('mpin');
                                            _loginCubit.validateOtp(
                                              context,
                                              _mobileNumberC.text.trim(),
                                              _otpC.text.trim(),
                                              isMpin ? "mpin" : "otp",
                                            );
                                          }
                                        },
                                        backgroundColor: AppColor.primary,
                                      ),
                                    ),
                                    verticalSpacing(),
                                    Visibility(
                                      visible:
                                          state.isSendOtp && state.isOtpFlow,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Text(
                                            "Didn’t Receive a code ? ",
                                          ),

                                          state.canResend
                                              ? GestureDetector(
                                                onTap: () {
                                                  _loginCubit.sendOTP(
                                                    context,
                                                    _mobileNumberC.text,
                                                  );
                                                },
                                                child: Text(
                                                  "Resend OTP",
                                                  style: AppTextStyle.ts14B(
                                                    color: AppColor.primary,
                                                  ),
                                                ),
                                              )
                                              : Text(
                                                "Resend in ${state.resendSeconds}s",
                                                style: AppTextStyle.ts14R(
                                                  color: AppColor.primary,
                                                ),
                                              ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          verticalSpacing(),
                          Divider(
                            thickness: 1.sp,
                            height: 1.sp,
                            color: AppColor.dividerColor,
                            indent: 10.sp,
                            endIndent: 10.sp,
                          ),
                          verticalSpacing(),
                          _buildSupportSection(),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Column(
      children: [
        Center(child: Image.asset(AppAssets.appLogo, width: 80, height: 80)),
        Text(
          "Welcome !",
          style: AppTextStyle.ts24B(),
          textAlign: TextAlign.center,
        ),
        Text(
          "Enter details to get started",
          style: AppTextStyle.ts14R(color: AppColor.grey),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildVerificationHeader({
    required String title,
    required bool showLogo,
  }) {
    return Column(
      children: [
        Center(child: Image.asset(AppAssets.appLogo, width: 80, height: 80)),
        Text(title, style: AppTextStyle.ts24B(), textAlign: TextAlign.center),
        if (title == "Verify OTP") ...[
          Text(
            "Sent to +91 ${_mobileNumberC.text}",
            style: AppTextStyle.ts14R(color: AppColor.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _buildSupportSection() {
    return Align(
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              "Need help? Contact our support",
              style: AppTextStyle.ts12M(color: AppColor.grey),
              textAlign: TextAlign.center,
            ),
            verticalSpacing(),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Expanded(
                  child: CustomClickToContactText(
                    type: ContactType.email,
                    value: "it@hrishabraj.com",
                  ),
                ),
                horizontalSpacing(),
                Expanded(
                  child: CustomClickToContactText(
                    type: ContactType.phone,
                    value: "+91 9594518028",
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
