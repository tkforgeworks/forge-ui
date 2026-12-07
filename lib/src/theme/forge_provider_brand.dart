import 'package:flutter/painting.dart';

/// The colours and assets a sign-in provider mandates for its button. These
/// are the provider's rules, not the brand's, so they live apart from
/// `ForgeBrand` and are the second place in `forge_ui` allowed to write a
/// colour literal. Nothing else may use them.
///
/// Google: https://developers.google.com/identity/branding-guidelines (the
/// "G" always in its standard colours; the label in Google Sans Medium 14/20;
/// 12 px before the logo, 10 px after it, 12 px after the text on Android).
///
/// Apple: https://developer.apple.com/design/human-interface-guidelines/sign-in-with-apple
/// (black, white or white-with-outline; logo and title both black or both
/// white; only Apple's logo artwork, its file as tall as the button, never
/// cropped; the title's font size 43% of the button's height; any corner
/// radius; at least 8% of the width between the title and the trailing edge).
abstract final class ForgeProviderBrand {
  // Google, light theme.
  static const googleLightFill = Color(0xFFFFFFFF);
  static const googleLightStroke = Color(0xFF747775);
  static const googleLightText = Color(0xFF1F1F1F);

  // Google, dark theme.
  static const googleDarkFill = Color(0xFF131314);
  static const googleDarkStroke = Color(0xFF8E918F);
  static const googleDarkText = Color(0xFFE3E3E3);

  // Google, neutral theme (no stroke).
  static const googleNeutralFill = Color(0xFFF2F2F2);
  static const googleNeutralText = Color(0xFF1F1F1F);

  /// The button label's typeface: a static Medium instance of Google Sans
  /// Flex (OFL 1.1), bundled in this package. The guideline names Google
  /// Sans Medium; Flex is Google's open rebuild of it.
  static const googleFamily = 'Google Sans Flex';

  /// Google's official "G", cropped from the pre-approved button assets,
  /// with 2x, 3x and 4x variants. All rights reserved by Google (see
  /// `NOTICE`); it is never recoloured or restyled.
  static const googleLogoAsset = 'assets/brand/providers/google_g.png';

  /// The guideline's logo size and paddings for Android.
  static const googleLogoSize = 20.0;
  static const googlePaddingBeforeLogo = 12.0;
  static const googlePaddingAfterLogo = 10.0;
  static const googlePaddingAfterText = 12.0;
  static const googleHeight = 40.0;

  // Apple. Within a button the logo and the title are both black or both
  // white; the fill is the other one.
  static const appleBlack = Color(0xFF000000);
  static const appleWhite = Color(0xFFFFFFFF);

  /// The stroke of Apple's "white with outline" style.
  static const appleOutline = Color(0xFF000000);

  /// Apple's left-aligned "Medium" logo file for buttons with a title (the
  /// default proportion of Apple's own button), from Apple's Sign in with
  /// Apple artwork. The file's built-in padding places the logo; it is drawn
  /// [appleHeight] tall and never cropped. `_black` is the black logo for the
  /// white styles, `_white` the white one for the black style. 1x plus
  /// 2.0x/3.0x/4.0x variants. All rights reserved by Apple (see `NOTICE`).
  static const appleLogoBlackAsset =
      'assets/brand/providers/apple_logo_black.png';
  static const appleLogoWhiteAsset =
      'assets/brand/providers/apple_logo_white.png';

  /// Apple's logo-only artwork (1:1, padding built in) at 24 px, for marking
  /// an Apple sign-in method in a list. Masked to a circle on an [appleBlack]
  /// or [appleWhite] disc, as the guidelines allow for logo-only art.
  static const appleMarkBlackAsset =
      'assets/brand/providers/apple_mark_black.png';
  static const appleMarkWhiteAsset =
      'assets/brand/providers/apple_mark_white.png';

  /// The same height as Google's button, so the provider rows match. Apple's
  /// minimum is 30.
  static const appleHeight = googleHeight;

  /// The logo file's width when drawn [appleHeight] tall (31 x 44 in Apple's
  /// artwork).
  static const appleLogoWidth = 31 * appleHeight / 44;

  /// Space before the logo file. 8 puts the Apple logo's centre where the
  /// Google "G"'s is (22 from the leading edge); the guidelines allow
  /// insetting the logo to align it with other providers' logos.
  static const applePaddingBeforeLogo = 8.0;

  /// The title's typeface. Apple prefers the system font but lets a custom
  /// button use another; this matches the Google row's.
  static const appleFamily = googleFamily;

  /// 43% of [appleHeight], Apple's title-to-height proportion, rounded.
  static const appleTitleSize = 17.0;

  /// Space after the title: keeps it at least 8% of the button's width from
  /// the trailing edge when the button is sized to its title.
  static const applePaddingAfterText = 20.0;
}

/// Which of Google's three approved button themes to draw. [auto] follows the
/// app theme's brightness.
enum ForgeProviderButtonTheme { auto, light, dark, neutral }

/// Which of Apple's three button styles to draw. [auto] follows the app
/// theme's brightness: [black] on a light theme, [white] on a dark one.
/// [whiteOutline] is for white or very light backgrounds.
enum ForgeAppleButtonStyle { auto, black, white, whiteOutline }
