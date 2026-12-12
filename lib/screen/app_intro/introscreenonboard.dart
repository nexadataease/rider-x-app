// ignore_for_file: library_private_types_in_public_api, use_super_parameters, deprecated_member_use
import 'package:dipsatch/constant/colors.dart';
import 'package:dipsatch/screen/app_intro/introdudction.dart';
import 'package:dipsatch/screen/signup.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class IntroScreenOnboarding extends StatefulWidget {
  final List<Introduction>? introductionList;

  const IntroScreenOnboarding({
    Key? key,
    this.introductionList,
  }) : super(key: key);

  @override
  _IntroScreenOnboardingState createState() => _IntroScreenOnboardingState();
}

class _IntroScreenOnboardingState extends State<IntroScreenOnboarding> {
  final PageController _pageController = PageController(initialPage: 0);
  int _currentPage = 0;

  List<Introduction> get _pages => widget.introductionList ?? const [];

  bool get _isLastPage => _currentPage == _pages.length - 1;

  void _goToSignup() {
    Get.offAll(
      const SignupScreen(),
      duration: const Duration(milliseconds: 300),
      transition: Transition.rightToLeft,
    );
  }

  void _onNext() {
    if (_isLastPage) {
      _goToSignup();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: primaryBackgroundColor.value,
        body: SafeArea(
          child: Column(
            children: [
              // Skip (hidden on the last page)
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, top: 6),
                  child: Opacity(
                    opacity: _isLastPage ? 0.0 : 1.0,
                    child: TextButton(
                      onPressed: _isLastPage ? null : _goToSignup,
                      child: Text(
                        'Skip',
                        style: TextStyle(
                          fontFamily: 'sfpro',
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: labelColor.value,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Swipeable pages
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (page) =>
                      setState(() => _currentPage = page),
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return _OnboardingPage(
                      imageUrl: page.imageUrl,
                      title: page.title,
                      subTitle: page.subTitle,
                      accent: primaryColor.value,
                      screenWidth: size.width,
                    );
                  },
                ),
              ),

              // Animated dot indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (i) => _Dot(
                    isActive: i == _currentPage,
                    color: primaryColor.value,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Gradient primary button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: appBgGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.value.withOpacity(0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: _onNext,
                        child: Center(
                          child: Text(
                            _isLastPage ? 'Get Started' : 'Next',
                            style: const TextStyle(
                              fontFamily: 'sfpro',
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String subTitle;
  final Color accent;
  final double screenWidth;

  const _OnboardingPage({
    Key? key,
    required this.imageUrl,
    required this.title,
    required this.subTitle,
    required this.accent,
    required this.screenWidth,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double imageSize =
        (screenWidth * 0.62).clamp(180, 320).toDouble();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Illustration layered over soft concentric circles
          SizedBox(
            height: imageSize + 56,
            width: imageSize + 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: imageSize + 44,
                  width: imageSize + 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withOpacity(0.06),
                  ),
                ),
                Container(
                  height: imageSize + 8,
                  width: imageSize + 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withOpacity(0.10),
                  ),
                ),
                ClipOval(
                  child: Image.asset(
                    imageUrl,
                    height: imageSize,
                    width: imageSize,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'sfpro',
              fontWeight: FontWeight.w700,
              fontSize: 28,
              letterSpacing: 0.2,
              color: headingColor.value,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            subTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'sfpro',
              fontWeight: FontWeight.w400,
              fontSize: 16,
              height: 1.5,
              color: labelColor.value,
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final bool isActive;
  final Color color;

  const _Dot({
    Key? key,
    required this.isActive,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: isActive ? 24 : 8,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        color: isActive ? color : const Color(0xFFE3E5EC),
      ),
    );
  }
}