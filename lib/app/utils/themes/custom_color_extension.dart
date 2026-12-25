import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

@immutable
class CustomColors extends ThemeExtension<CustomColors> {
  const CustomColors({
    required this.bgColor,
    required this.greyTextColor,
    required this.greyBg,
    required this.textfieldFillColor,
    required this.appBarIcBg,
    required this.transparent,
    required this.red,
    required this.black,
    required this.white,
    required this.darkGrey,
    required this.primaryColor,
    required this.darkGreyBorder,
    required this.bgOneColor,
    required this.bgTwoColor,
    required this.chatbgcolor,
    required this.blueText,
    required this.greyBorder,
    required this.greyContainerBg,
    required this.green,
    required this.orange,
    required this.yellow,
    required this.blue,
    required this.subGreyColor,
    required this.greyContainerBorder,
  });

  final Color? bgColor;
  final Color? greyTextColor;
  final Color? greyBg;
  final Color? textfieldFillColor;
  final Color? appBarIcBg;
  final Color? transparent;
  final Color? red;
  final Color? black;
  final Color? white;
  final Color? darkGrey;
  final Color? primaryColor;
  final Color? darkGreyBorder;
  final Color? bgOneColor;
  final Color? bgTwoColor;
  final Color? chatbgcolor;
  final Color? blueText;
  final Color? greyBorder;
  final Color? greyContainerBg;
  final Color? green;
  final Color? orange;
  final Color? yellow;
  final Color? blue;
  final Color? subGreyColor;
  final Color? greyContainerBorder;

  // Default light theme colors
  static const light = CustomColors(
    primaryColor: AppColors.primaryBlue,
    bgColor: AppColors.mainBg,
    greyBg: AppColors.secondaryBg,
    greyContainerBg: AppColors.cardBg,
    darkGreyBorder: AppColors.strongBorder,
    greyTextColor: AppColors.secondaryText,
    textfieldFillColor: AppColors.mainBg,
    appBarIcBg: AppColors.darkRoyalBlue,
    transparent: Colors.transparent,
    red: AppColors.error,
    black: AppColors.primaryText,
    white: AppColors.whiteText,
    darkGrey: AppColors.strongBorder,
    bgOneColor: AppColors.lightBlueBg,
    bgTwoColor: AppColors.secondaryBg,
    chatbgcolor: AppColors.lightBlueBg,
    blueText: AppColors.primaryBlue,
    greyBorder: AppColors.defaultBorder,
    green: AppColors.agricultureGreen,
    orange: AppColors.sunriseOrange,
    yellow: AppColors.sunriseOrange,
    blue: AppColors.info,
    subGreyColor: AppColors.mutedText,
    greyContainerBorder: AppColors.defaultBorder,
  );

  // Default dark theme colors
  static const dark = CustomColors(
    primaryColor: AppColors.primaryBlue,
    bgColor: Color(0xff0B1324),
    greyBg: Color(0xff111C33),
    greyContainerBg: Color(0xff16223C),
    darkGreyBorder: Color(0xff334155),
    greyTextColor: Color(0xffCBD5E1),
    textfieldFillColor: Color(0xff111C33),
    appBarIcBg: AppColors.darkRoyalBlue,
    transparent: Colors.transparent,
    red: AppColors.error,
    black: AppColors.whiteText,
    white: Color(0xff16223C),
    darkGrey: Color(0xff475569),
    bgOneColor: Color(0xff111C33),
    bgTwoColor: Color(0xff16223C),
    chatbgcolor: Color(0xff111C33),
    blueText: Color(0xff60A5FA),
    greyBorder: Color(0xff1E293B),
    green: AppColors.freshGreen,
    orange: AppColors.sunriseOrange,
    yellow: AppColors.sunriseOrange,
    blue: AppColors.primaryBlue,
    subGreyColor: AppColors.mutedText,
    greyContainerBorder: Color(0xff1E293B),
  );

  @override
  CustomColors copyWith({
    Color? greyTextColor,
    Color? bgColor,
    Color? greyBg,
    Color? greyContainerBg,
    Color? textfieldFillColor,
    Color? appBarIcBg,
    Color? transparent,
    Color? red,
    Color? black,
    Color? white,
    Color? darkGrey,
    Color? primaryColor,
    Color? darkGreyBorder,
    Color? bgOneColor,
    Color? bgTwoColor,
    Color? chatbgcolor,
    Color? blueText,
    Color? greyBorder,
    Color? green,
    Color? orange,
    Color? yellow,
    Color? blue,
    Color? subGreyColor,
    Color? greyContainerBorder,
  }) {
    return CustomColors(
      greyTextColor: greyTextColor ?? this.greyTextColor,
      bgColor: bgColor ?? this.bgColor,
      greyBg: greyBg ?? this.greyBg,
      textfieldFillColor: textfieldFillColor ?? this.textfieldFillColor,
      appBarIcBg: appBarIcBg ?? this.appBarIcBg,
      transparent: transparent ?? this.transparent,
      red: red ?? this.red,
      black: black ?? this.black,
      white: white ?? this.white,
      darkGrey: darkGrey ?? this.darkGrey,
      primaryColor: primaryColor ?? this.primaryColor,
      darkGreyBorder: darkGreyBorder ?? this.darkGreyBorder,
      bgOneColor: bgOneColor ?? this.bgOneColor,
      bgTwoColor: bgTwoColor ?? this.bgTwoColor,
      chatbgcolor: chatbgcolor ?? this.chatbgcolor,
      blueText: blueText ?? this.blueText,
      greyBorder: greyBorder ?? this.greyBorder,
      greyContainerBg: greyContainerBg ?? this.greyContainerBg,
      green: green ?? this.green,
      orange: orange ?? this.orange,
      yellow: yellow ?? this.yellow,
      blue: blue ?? this.blue,
      subGreyColor: subGreyColor ?? this.subGreyColor,
      greyContainerBorder: greyContainerBorder ?? this.greyContainerBorder,
    );
  }

  @override
  CustomColors lerp(ThemeExtension<CustomColors>? other, double t) {
    if (other is! CustomColors) return this;
    return CustomColors(
      bgColor: Color.lerp(bgColor, other.bgColor, t),
      greyBg: Color.lerp(greyBg, other.greyBg, t),
      greyTextColor: Color.lerp(greyTextColor, other.greyTextColor, t),
      textfieldFillColor: Color.lerp(
        textfieldFillColor,
        other.textfieldFillColor,
        t,
      ),
      appBarIcBg: Color.lerp(appBarIcBg, other.appBarIcBg, t),
      transparent: Color.lerp(transparent, other.transparent, t),
      red: Color.lerp(red, other.red, t),
      black: Color.lerp(black, other.black, t),
      white: Color.lerp(white, other.white, t),
      darkGrey: Color.lerp(darkGrey, other.darkGrey, t),
      primaryColor: Color.lerp(primaryColor, other.primaryColor, t),
      darkGreyBorder: Color.lerp(darkGreyBorder, other.darkGreyBorder, t),
      bgOneColor: Color.lerp(bgOneColor, other.bgOneColor, t),
      bgTwoColor: Color.lerp(bgTwoColor, other.bgTwoColor, t),
      chatbgcolor: Color.lerp(chatbgcolor, other.chatbgcolor, t),
      blueText: Color.lerp(blueText, other.blueText, t),
      greyBorder: Color.lerp(greyBorder, other.greyBorder, t),
      greyContainerBg: Color.lerp(greyContainerBg, other.greyContainerBg, t),
      green: Color.lerp(green, other.green, t),
      orange: Color.lerp(orange, other.orange, t),
      yellow: Color.lerp(yellow, other.yellow, t),
      blue: Color.lerp(blue, other.blue, t),
      subGreyColor: Color.lerp(subGreyColor, other.subGreyColor, t),
      greyContainerBorder: Color.lerp(
        greyContainerBorder,
        other.greyContainerBorder,
        t,
      ),
    );
  }
}

extension ThemeDataCustomColors on ThemeData {
  CustomColors get customColors {
    final customColors = extension<CustomColors>();
    if (customColors == null) {
      return CustomColors.light;
    }
    return customColors;
  }
}
