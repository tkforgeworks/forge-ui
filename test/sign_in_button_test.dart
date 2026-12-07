import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_ui/forge_ui.dart';
import 'package:heroicons/heroicons.dart';

import 'support.dart';

void main() {
  Material googleSurface(WidgetTester tester) => tester.widget<Material>(
    find
        .ancestor(
          of: find.text('Continue with Google'),
          matching: find.byType(Material),
        )
        .first,
  );

  testWidgets('Google: light colours, Google Sans Flex, pill, 40 high', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        ForgeSignInButton(
          provider: ForgeSignInProvider.google,
          onPressed: () => taps++,
        ),
      ),
    );
    final surface = googleSurface(tester);
    expect(surface.color, ForgeProviderBrand.googleLightFill);
    final shape = surface.shape! as StadiumBorder;
    expect(shape.side.color, ForgeProviderBrand.googleLightStroke);
    final style = tester.widget<Text>(find.text('Continue with Google')).style!;
    expect(style.fontFamily, 'packages/forge_ui/Google Sans Flex');
    expect(style.fontWeight, FontWeight.w500);
    expect(style.fontSize, 14);
    expect(style.color, ForgeProviderBrand.googleLightText);
    expect(tester.getSize(find.byType(InkWell)).height, 40);
    await tester.tap(find.text('Continue with Google'));
    expect(taps, 1);
  });

  testWidgets('Google follows a dark theme, or the neutral override', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        ForgeSignInButton(
          provider: ForgeSignInProvider.google,
          onPressed: () {},
        ),
        dark: true,
      ),
    );
    var surface = googleSurface(tester);
    expect(surface.color, ForgeProviderBrand.googleDarkFill);
    expect(
      (surface.shape! as StadiumBorder).side.color,
      ForgeProviderBrand.googleDarkStroke,
    );
    expect(
      tester.widget<Text>(find.text('Continue with Google')).style!.color,
      ForgeProviderBrand.googleDarkText,
    );

    await tester.pumpWidget(
      wrap(
        ForgeSignInButton(
          provider: ForgeSignInProvider.google,
          theme: ForgeProviderButtonTheme.neutral,
          onPressed: () {},
        ),
        dark: true,
      ),
    );
    surface = googleSurface(tester);
    expect(surface.color, ForgeProviderBrand.googleNeutralFill);
    expect((surface.shape! as StadiumBorder).side, BorderSide.none);
  });

  testWidgets('busy shows a progress ring and ignores taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        ForgeSignInButton(
          provider: ForgeSignInProvider.google,
          busy: true,
          onPressed: () => taps++,
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    await tester.tap(find.text('Continue with Google'));
    expect(taps, 0);
    expect(tester.widget<InkWell>(find.byType(InkWell)).onTap, isNull);
  });

  testWidgets('email is an outlined button with an envelope', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        ForgeSignInButton(
          provider: ForgeSignInProvider.email,
          label: 'Use my email',
          onPressed: () => taps++,
        ),
      ),
    );
    expect(find.byType(OutlinedButton), findsOneWidget);
    expect(find.text('Use my email'), findsOneWidget);
    expect(
      tester.widget<HeroIcon>(find.byType(HeroIcon)).icon,
      HeroIcons.envelope,
    );
    await tester.tap(find.text('Use my email'));
    expect(taps, 1);
  });

  Material appleSurface(WidgetTester tester) => tester.widget<Material>(
    find
        .ancestor(
          of: find.text('Continue with Apple'),
          matching: find.byType(Material),
        )
        .first,
  );

  String appleLogo(WidgetTester tester) =>
      (tester.widget<Image>(find.byType(Image)).image as AssetImage).assetName;

  testWidgets('Apple: black on a light theme, title at 43% of 40, pill', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        ForgeSignInButton(
          provider: ForgeSignInProvider.apple,
          onPressed: () => taps++,
        ),
      ),
    );
    final surface = appleSurface(tester);
    expect(surface.color, ForgeProviderBrand.appleBlack);
    expect((surface.shape! as StadiumBorder).side, BorderSide.none);
    expect(appleLogo(tester), ForgeProviderBrand.appleLogoWhiteAsset);
    final style = tester.widget<Text>(find.text('Continue with Apple')).style!;
    expect(style.fontFamily, 'packages/forge_ui/Google Sans Flex');
    expect(style.fontWeight, FontWeight.w500);
    expect(style.fontSize, 17);
    expect(style.color, ForgeProviderBrand.appleWhite);
    // The same height as Google's, so the provider rows match.
    expect(tester.getSize(find.byType(InkWell)).height, 40);
    // Apple's logo file is drawn as tall as the button.
    expect(
      tester.getSize(
        find
            .ancestor(of: find.byType(Image), matching: find.byType(SizedBox))
            .first,
      ),
      const Size(ForgeProviderBrand.appleLogoWidth, 40),
    );
    await tester.tap(find.text('Continue with Apple'));
    expect(taps, 1);
  });

  testWidgets('Apple: white on a dark theme; styles override the theme', (
    tester,
  ) async {
    Future<void> pump(ForgeAppleButtonStyle style, {bool dark = false}) =>
        tester.pumpWidget(
          wrap(
            ForgeSignInButton(
              provider: ForgeSignInProvider.apple,
              appleStyle: style,
              onPressed: () {},
            ),
            dark: dark,
          ),
        );
    Color? titleColor() =>
        tester.widget<Text>(find.text('Continue with Apple')).style!.color;

    await pump(ForgeAppleButtonStyle.auto, dark: true);
    var surface = appleSurface(tester);
    expect(surface.color, ForgeProviderBrand.appleWhite);
    expect((surface.shape! as StadiumBorder).side, BorderSide.none);
    expect(titleColor(), ForgeProviderBrand.appleBlack);
    expect(appleLogo(tester), ForgeProviderBrand.appleLogoBlackAsset);

    await pump(ForgeAppleButtonStyle.whiteOutline);
    surface = appleSurface(tester);
    expect(surface.color, ForgeProviderBrand.appleWhite);
    expect(
      (surface.shape! as StadiumBorder).side.color,
      ForgeProviderBrand.appleOutline,
    );
    expect(titleColor(), ForgeProviderBrand.appleBlack);
    expect(appleLogo(tester), ForgeProviderBrand.appleLogoBlackAsset);

    await pump(ForgeAppleButtonStyle.black, dark: true);
    expect(appleSurface(tester).color, ForgeProviderBrand.appleBlack);
    expect(titleColor(), ForgeProviderBrand.appleWhite);

    await pump(ForgeAppleButtonStyle.white);
    expect(appleSurface(tester).color, ForgeProviderBrand.appleWhite);
    expect(titleColor(), ForgeProviderBrand.appleBlack);
  });

  testWidgets('Apple: busy shows a ring in the logo slot and ignores taps', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        ForgeSignInButton(
          provider: ForgeSignInProvider.apple,
          busy: true,
          onPressed: () => taps++,
        ),
      ),
    );
    final ring = find.byType(CircularProgressIndicator);
    expect(ring, findsOneWidget);
    expect(
      tester.widget<CircularProgressIndicator>(ring).color,
      ForgeProviderBrand.appleWhite,
    );
    expect(find.byType(Image), findsNothing);
    await tester.tap(find.text('Continue with Apple'));
    expect(taps, 0);
    expect(tester.widget<InkWell>(find.byType(InkWell)).onTap, isNull);
  });

  testWidgets('a null onPressed disables and fades either brand button', (
    tester,
  ) async {
    for (final provider in [
      ForgeSignInProvider.google,
      ForgeSignInProvider.apple,
    ]) {
      await tester.pumpWidget(
        wrap(ForgeSignInButton(provider: provider, onPressed: null)),
      );
      expect(tester.widget<InkWell>(find.byType(InkWell)).onTap, isNull);
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.62);
      expect(
        tester.getSemantics(find.byType(InkWell)),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
    }
  });

  test('labels and linked sign-ins are plain values', () {
    expect(
      ForgeSignInButton.labelFor(ForgeSignInProvider.email),
      'Continue with Email',
    );
    // The same verb as Google's, one of the three titles Apple allows.
    expect(
      ForgeSignInButton.labelFor(ForgeSignInProvider.apple),
      'Continue with Apple',
    );
    expect(ForgeSignInProvider.google.label, 'Google');
    expect(
      const ForgeLinkedSignIn(
        provider: ForgeSignInProvider.google,
        email: 'a@b.c',
      ),
      const ForgeLinkedSignIn(
        provider: ForgeSignInProvider.google,
        email: 'a@b.c',
      ),
    );
  });
}
