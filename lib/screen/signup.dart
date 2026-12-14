// ignore_for_file: file_names, use_super_parameters, unnecessary_import, avoid_print, prefer_final_fields, unused_field, strict_top_level_inference, use_build_context_synchronously, deprecated_member_use
import 'dart:typed_data';
import 'package:dipsatch/constant/colors.dart';
import 'package:dipsatch/controller/appController.dart';
import 'package:dipsatch/screen/login.dart';
import 'package:dipsatch/utils/util.dart';
import 'package:dipsatch/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dipsatch/models/user_role.dart';
import 'package:dipsatch/screen/dashboard/dashboard_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final appController = Get.find<AppController>();

  TextEditingController fNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController passController = TextEditingController();
  TextEditingController confirmPassController = TextEditingController();
  TextEditingController profileController = TextEditingController();
  final selectedRole = Rxn<UserRole>();

  var fNameError = ''.obs;
  var phoneError = ''.obs;
  var nameError = ''.obs;
  var emailError = ''.obs;
  var passError = ''.obs;
  var confirmPassError = ''.obs;
  var currencyError = ''.obs;
  var checkBoxErr = ''.obs;

  var checkBox = false.obs;
  bool _isLoading = false;
  Uint8List? _image;
  final jobRoleCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  selectImage() async {
    Uint8List? im = await pickImage(ImageSource.gallery);

    if (im != null) {
      setState(() {
        _image = im;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: primaryBackgroundColor.value,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gradient header + overlapping avatar
              SizedBox(
                height: 260,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: appBgGradient,
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(32),
                          bottomRight: Radius.circular(32),
                        ),
                      ),
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () => Get.back(),
                                child: Container(
                                  height: 38,
                                  width: 38,
                                  alignment: Alignment.centerLeft,
                                  color: Colors.transparent,
                                  child: const Icon(
                                    Icons.arrow_back_ios,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                "Create account",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: "sfpro",
                                ),
                              ),
                             
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 140,
                      left: 0,
                      right: 0,
                      child: Center(child: _buildAvatar()),
                    ),
                  ],
                ),
              ),

              // Form
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),

                    InputFieldsWithSeparateIcon(
                      headerText: "Full Name",
                      hintText: "Full Name",
                      svg: 'person',
                      onChange: (val) {
                        if (val != null && val != '') {
                          fNameError.value = '';
                        }
                      },
                      textController: fNameController,
                      hasHeader: true,
                    ),
                    const SizedBox(height: 6),

                    InputFieldsWithSeparateIcon(
                      headerText: "Email",
                      hintText: "Email Address",
                      svg: 'email',
                      onChange: (val) {
                        if (val != null && val != '') {
                          emailError.value = '';
                        }
                      },
                      textController: emailController,
                      hasHeader: true,
                    ),
                    const SizedBox(height: 6),

                    InputFieldsWithSeparateIcon(
                      headerText: "Phone Number",
                      hintText: "Phone Number",
                      svg: 'lock',
                      onChange: (val) {
                        if (val != null && val != '') {
                          phoneError.value = '';
                        }
                      },
                      textController: phoneController,
                      hasHeader: true,
                    ),
                                          const SizedBox(height: 6),
                    _buildRoleDropdown(),

                    const SizedBox(height: 6),


                    InputFieldPassword(
                      headerText: "Password",
                      svg: 'lock',
                      hintText: "********",
                      onChange: (value) {
                        if (value != null && value != '') {
                          passError.value = '';
                        }
                      },
                      textController: passController,
                    ),
                    const SizedBox(height: 6),

                    InputFieldPassword(
                      headerText: "Confirm Password",
                      svg: 'lock',
                      hintText: "********",
                      onChange: (value) {
                        if (value != null && value != '') {
                          confirmPassError.value = '';
                        }
                      },
                      textController: confirmPassController,
                    ),
                    const SizedBox(height: 10),

                    // Terms row (overflow-safe)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 24,
                          width: 24,
                          child: Checkbox(
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            activeColor: primaryColor.value,
                            checkColor: Colors.white,
                            value: checkBox.value,
                            onChanged: (bool? value) {
                              checkBox.value = value!;
                              checkBoxErr.value = '';
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              
                            },
                            child: Text.rich(
                              TextSpan(
                                style: TextStyle(
                                  color: headingColor.value,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w300,
                                  fontFamily: "sfpro",
                                  height: 1.4,
                                ),
                                children: [
                                  const TextSpan(text: "I agree to all the "),
                                  TextSpan(
                                    text: "Terms & Conditions",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: primaryColor.value,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Gradient primary button
                    _gradientButton(
                      label: "Create Account",
                      loading: appController.registerLoader.value,
                      onTap: () => _submit(),
                    ),
                    const SizedBox(height: 18),

                    Center(
                      child: InkWell(
                        onTap: () {
                          Get.to(const LoginScreen());
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Already have an account?",
                              style: TextStyle(
                                  color: headingColor.value,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w300,
                                  fontFamily: "sfpro",
                                  height: 1.40),
                            ),
                            Text(
                              " Sign In",
                              style: TextStyle(
                                  color: primaryColor.value,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: "sfpro",
                                  
                                  height: 1.40),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

Widget _buildRoleDropdown() {
  OutlineInputBorder border([Color? c]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: c == null ? BorderSide.none : BorderSide(color: c, width: 1.5),
      );

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "Join as",
        style: TextStyle(
          color: headingColor.value,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          fontFamily: "sfpro",
        ),
      ),
      const SizedBox(height: 8),
      DropdownButtonFormField<UserRole>(
        value: selectedRole.value,
        isExpanded: true,
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
        dropdownColor: cardColor.value,
        decoration: InputDecoration(
          filled: true,
          fillColor: inputFieldBackgroundColor.value,
          hintText: "Select account type",
          hintStyle: TextStyle(color: placeholderColor, fontSize: 14),
          prefixIcon: Icon(Icons.badge_outlined, color: placeholderColor),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: border(),
          enabledBorder: border(),
          focusedBorder: border(primaryColor.value),
        ),
        items: UserRole.values
            .map((r) => DropdownMenuItem<UserRole>(
                  value: r,
                  child: Text(
                    r.label,
                    style: TextStyle(color: headingColor.value, fontSize: 14),
                  ),
                ))
            .toList(),
        onChanged: (r) => selectedRole.value = r,
      ),
    ],
  );
}

void _warn(String msg) =>
    Get.snackbar('Check your details', msg, snackPosition: SnackPosition.BOTTOM);

void _submit() {
  final name = fNameController.text.trim();
  final email = emailController.text.trim();
  final phone = phoneController.text.trim();
  final role = selectedRole.value;

  if (name.isEmpty) return _warn('Enter your full name.');
  if (!GetUtils.isEmail(email)) return _warn('Enter a valid email address.');
  if (phone.length < 10) return _warn('Enter a valid phone number.');
  if (role == null) {
    return _warn('Select whether you are a customer, rider or truck driver.');
  }
  if (passController.text.length < 6) {
    return _warn('Password must be at least 6 characters.');
  }
  if (passController.text != confirmPassController.text) {
    return _warn('Passwords do not match.');
  }
  if (!checkBox.value) return _warn('Please accept the Terms & Conditions.');

  // TODO: call your backend here, e.g.
  // POST /auth/register { fullName, email, phone, password, role: role.apiValue }
  // and only continue on success. Validate the role on the server too.

  appController.userName.value = name;
  appController.email.value = email;
  appController.phone.value = phone;
  appController.acctType.value = role.apiValue;

  Get.offAll(() => const DashboardScreen());
}
  Widget _gradientButton({
    required String label,
    required bool loading,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: appBgGradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: primaryColor.value.withOpacity(0.30),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: loading ? null : onTap,
            child: Center(
              child: loading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: "sfpro",
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return SizedBox(
      height: 116,
      width: 116,
      child: Stack(
        children: [
          Container(
            height: 116,
            width: 116,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primaryBackgroundColor.value,
              border: Border.all(
                color: primaryBackgroundColor.value,
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipOval(
              child: _image != null
                  ? Image.memory(
                      _image!,
                      fit: BoxFit.cover,
                      width: 116,
                      height: 116,
                    )
                  : Container(
                      color: primaryColor.value.withOpacity(0.08),
                      child: Center(
                        child: Icon(
                          Icons.person,
                          size: 58,
                          color: primaryColor.value.withOpacity(0.5),
                        ),
                      ),
                    ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: selectImage,
              child: Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: primaryColor.value,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: primaryBackgroundColor.value,
                    width: 3,
                  ),
                ),
                child: const Icon(
                  Icons.add_a_photo,
                  color: Colors.white,
                  size: 17,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  
}