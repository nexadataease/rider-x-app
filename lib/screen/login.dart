// ignore_for_file: deprecated_member_use, use_super_parameters, use_build_context_synchronously, strict_top_level_inference, strict_top_level_inference, duplicate_ignore

import 'package:dipsatch/assistant/assistant.dart';
import 'package:dipsatch/constant/colors.dart';
import 'package:dipsatch/controller/appController.dart';
import 'package:dipsatch/screen/dashboard/dashboard_screen.dart';
import 'package:dipsatch/screen/signup.dart';
import 'package:dipsatch/services/utilservice.dart';
import 'package:dipsatch/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:dipsatch/models/user_role.dart';
import 'package:shared_preferences/shared_preferences.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final appController = Get.find<AppController>();

  TextEditingController emailController = TextEditingController();
  TextEditingController passController = TextEditingController();
  var passErr = ''.obs;
  bool _isLoading = false;
  var emailErr = ''.obs;
  // ignore: unused_field
    late final RiderXApi _riderXApi = RiderXApi();


  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final accent = primaryColor.value;
    final heading = headingColor.value;

    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(0.0),
          child: AppBar(
            backgroundColor: primaryBackgroundColor.value,
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: primaryBackgroundColor.value,
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: appController.isDark.value == true
                  ? Brightness.dark
                  : Brightness.light,
            ),
            elevation: 0,
          ),
        ),
        backgroundColor: primaryBackgroundColor.value,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),

                // ---------- Logo ----------
                Container(
                  height: 72,
                  width: 72,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.center,
                  child: Image.asset(
                    "images/logo.png",
                    width: 38,
                    height: 38,
                  ),
                ),

                const SizedBox(height: 28),

                // ---------- Welcome header ----------
                Text(
                  "Welcome back",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    fontFamily: "sfpro",
                    color: heading,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Log in to continue to your account.",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    fontFamily: "sfpro",
                    color: heading.withValues(alpha: 0.55),
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 36),

                // ---------- Email ----------
                InputFieldsWithSeparateIcon(
                  headerText: "Email",
                  hintText: "Email Address",
                  svg: 'email',
                  onChange: (val) {
                    if (val != null && val != '') {
                      emailErr.value = '';
                    }
                  },
                  textController: emailController,
                  hasHeader: true,
                ),

                const SizedBox(height: 6),

                // ---------- Password ----------
                InputFieldPassword(
                  headerText: "Password",
                  svg: 'lock',
                  hintText: '• • • • • • • •',
                  onChange: (val) {
                    if (val != null && val != '') {
                      passErr.value = '';
                    }
                  },
                  textController: passController,
                ),

                // ---------- Forgot password ----------
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        "Forgot password?",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          fontFamily: "sfpro",
                          color: accent,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ---------- Log in button ----------
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      disabledBackgroundColor: accent.withValues(alpha: 0.6),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => verifyFields(),
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            "Log in",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 24),

                // ---------- Sign up ----------
                Center(
                  child: InkWell(
                    onTap: () => Get.to(const SignupScreen()),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: TextStyle(
                              color: heading.withValues(alpha: 0.6),
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              fontFamily: "sfpro",
                            ),
                          ),
                          Text(
                            " Sign Up",
                            style: TextStyle(
                              color: accent,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              fontFamily: "sfpro",
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

   verifyFields() async {
    if (emailController.text.trim() == '') {
      emailErr.value = 'Please enter your email.';
    } else if (UtilService().isEmail(emailController.text) == false) {
      emailErr.value = 'Invalid Email.';
    } else if (passController.text.trim() == '') {
      passErr.value = 'Please enter your password.';
    } else {
      setState(() {
        _isLoading = true;
      });

      try {
        appController.loginLoader.value = true;
   final data = await _riderXApi.login(
    emailController.text.trim(), passController.text.trim());

    final user = Map<String, dynamic>.from(data['user'] ?? {});
final role = UserRoleX.fromBackend(
  user['role']?.toString(),
  user['vehicleType']?.toString(),
);

appController.token.value = data['token'].toString();
appController.userId.value = (user['id'] ?? '').toString();
appController.userName.value = (user['name'] ?? '').toString();
appController.acctType.value = role.apiValue;

final prefs = await SharedPreferences.getInstance();
await prefs.setString('token', appController.token.value);
await prefs.setString('userId', appController.userId.value);
await prefs.setString('userName', appController.userName.value);
await prefs.setString('acctType', appController.acctType.value);


        Get.offAll(() => DashboardScreen());
      } catch (e) {
        Get.snackbar("Login Failed", e.toString().replaceAll("Exception: ", ""),
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.redAccent,
            colorText: Colors.white);
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          appController.loginLoader.value = false;
        }
      }
    }
  }
}