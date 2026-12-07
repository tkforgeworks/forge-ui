import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_ui/forge_ui.dart';

import 'support.dart';

void main() {
  Widget page(Widget child) => wrap(SingleChildScrollView(child: child));

  testWidgets('signed out shows the signedOut widget only', (tester) async {
    await tester.pumpWidget(
      page(
        ForgeAccountSettings(
          onSignOut: ({required eraseLocal}) async {},
          signedOut: const Text('PANEL'),
        ),
      ),
    );
    expect(find.text('PANEL'), findsOneWidget);
    expect(find.text('Sign out'), findsNothing);
  });

  testWidgets('signed in: groups, username saved on Done, link rows', (
    tester,
  ) async {
    final saved = <String?>[];
    ForgeSignInProvider? linked;
    var setPassword = 0;
    await tester.pumpWidget(
      page(
        ForgeAccountSettings(
          email: 'tim@example.com',
          username: 'Tim',
          onUsernameChanged: saved.add,
          linked: const [
            ForgeLinkedSignIn(
              provider: ForgeSignInProvider.email,
              email: 'tim@example.com',
            ),
          ],
          onLink: (p) => linked = p,
          onSetPassword: () => setPassword++,
          status: const Text('STATUS'),
          onSignOut: ({required eraseLocal}) async {},
          onDeleteAccount: () async => null,
        ),
      ),
    );
    expect(find.text('tim@example.com'), findsNWidgets(2)); // header + method
    expect(find.text('CONNECTED'), findsOneWidget);
    expect(find.text('STATUS'), findsOneWidget);
    expect(find.text('BACKUP'), findsOneWidget);
    // Email is linked, so "Set a password" is hidden; Google is not, so
    // "Link Google" shows.
    expect(find.byKey(ForgeAccountSettings.setPasswordKey), findsNothing);
    await tester.tap(find.byKey(ForgeAccountSettings.linkGoogleKey));
    expect(linked, ForgeSignInProvider.google);
    expect(setPassword, 0);

    await tester.enterText(
      find.byKey(ForgeAccountSettings.usernameFieldKey),
      '  Timothy ',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(saved, ['Timothy']);
    // Same value again is not re-saved; blank clears.
    await tester.enterText(
      find.byKey(ForgeAccountSettings.usernameFieldKey),
      '',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(saved, ['Timothy', null]);
  });

  testWidgets('a Google-only account offers Set a password, not Link Google', (
    tester,
  ) async {
    await tester.pumpWidget(
      page(
        ForgeAccountSettings(
          email: 'tim@example.com',
          linked: const [
            ForgeLinkedSignIn(
              provider: ForgeSignInProvider.google,
              email: 'tim@example.com',
            ),
          ],
          onLink: (_) {},
          onSetPassword: () {},
          onSignOut: ({required eraseLocal}) async {},
        ),
      ),
    );
    expect(find.byKey(ForgeAccountSettings.linkGoogleKey), findsNothing);
    expect(find.byKey(ForgeAccountSettings.setPasswordKey), findsOneWidget);
    expect(find.byKey(ForgeAccountSettings.usernameFieldKey), findsNothing);
    expect(find.byKey(ForgeAccountSettings.deleteKey), findsNothing);
  });

  testWidgets('Link Apple is opt-in: Google alone by default', (tester) async {
    Widget settings({Set<ForgeSignInProvider>? linkable}) => page(
      linkable == null
          ? ForgeAccountSettings(
              email: 'tim@example.com',
              onLink: (_) {},
              onSignOut: ({required eraseLocal}) async {},
            )
          : ForgeAccountSettings(
              email: 'tim@example.com',
              onLink: (_) {},
              linkable: linkable,
              onSignOut: ({required eraseLocal}) async {},
            ),
    );
    final linkRows = find.byWidgetPredicate(
      (w) =>
          w is ListTile &&
          w.title is Text &&
          ((w.title! as Text).data ?? '').startsWith('Link '),
    );

    // The default: what an app that pinned v0.2 sees after re-pinning.
    await tester.pumpWidget(settings());
    expect(find.byKey(ForgeAccountSettings.linkGoogleKey), findsOneWidget);
    expect(find.byKey(ForgeAccountSettings.linkAppleKey), findsNothing);

    // Apple only, no Google.
    await tester.pumpWidget(settings(linkable: {ForgeSignInProvider.apple}));
    expect(find.byKey(ForgeAccountSettings.linkGoogleKey), findsNothing);
    expect(find.byKey(ForgeAccountSettings.linkAppleKey), findsOneWidget);

    // Email in the set is ignored: no "Link Email" row, no error.
    await tester.pumpWidget(
      settings(linkable: ForgeSignInProvider.values.toSet()),
    );
    expect(linkRows, findsNWidgets(2));
    expect(find.text('Link Email'), findsNothing);
  });

  testWidgets('Link Apple: offered until Apple is linked, then its mark', (
    tester,
  ) async {
    final links = <ForgeSignInProvider>[];
    const both = {ForgeSignInProvider.google, ForgeSignInProvider.apple};
    Widget settings(
      List<ForgeLinkedSignIn> linked, {
      bool offerLinks = true,
      bool busy = false,
    }) => page(
      ForgeAccountSettings(
        email: 'tim@example.com',
        linked: linked,
        onLink: offerLinks ? links.add : null,
        linkable: both,
        busy: busy,
        onSignOut: ({required eraseLocal}) async {},
      ),
    );
    String asset(Finder image) =>
        (tester.widget<Image>(image).image as AssetImage).assetName;
    Finder markIn(Key key) =>
        find.descendant(of: find.byKey(key), matching: find.byType(Image));

    const email = ForgeLinkedSignIn(
      provider: ForgeSignInProvider.email,
      email: 'tim@example.com',
    );
    await tester.pumpWidget(settings(const [email]));
    expect(find.byKey(ForgeAccountSettings.linkGoogleKey), findsOneWidget);
    expect(find.byKey(ForgeAccountSettings.linkAppleKey), findsOneWidget);
    expect(find.text('Link Apple'), findsOneWidget);
    // Apple's logo-only artwork, the white logo on a black disc.
    expect(
      asset(markIn(ForgeAccountSettings.linkAppleKey)),
      ForgeProviderBrand.appleMarkWhiteAsset,
    );
    await tester.tap(find.byKey(ForgeAccountSettings.linkAppleKey));
    await tester.tap(find.byKey(ForgeAccountSettings.linkGoogleKey));
    expect(links, [ForgeSignInProvider.apple, ForgeSignInProvider.google]);

    // Busy disables it.
    await tester.pumpWidget(settings(const [email], busy: true));
    await tester.tap(find.byKey(ForgeAccountSettings.linkAppleKey));
    expect(links, hasLength(2));

    // No onLink, no link rows.
    await tester.pumpWidget(settings(const [email], offerLinks: false));
    expect(find.byKey(ForgeAccountSettings.linkAppleKey), findsNothing);
    expect(find.byKey(ForgeAccountSettings.linkGoogleKey), findsNothing);

    // Linked: no "Link Apple"; Google is still offered, and the linked row
    // carries the Apple mark (black on a dark theme's white disc).
    await tester.pumpWidget(
      wrap(
        SingleChildScrollView(
          child: ForgeAccountSettings(
            email: 'tim@example.com',
            linked: const [
              ForgeLinkedSignIn(provider: ForgeSignInProvider.apple),
            ],
            onLink: links.add,
            linkable: both,
            onSignOut: ({required eraseLocal}) async {},
          ),
        ),
        dark: true,
      ),
    );
    await tester.pumpAndSettle(); // the theme animates to dark
    expect(find.byKey(ForgeAccountSettings.linkAppleKey), findsNothing);
    expect(find.byKey(ForgeAccountSettings.linkGoogleKey), findsOneWidget);
    final appleRow = find.ancestor(
      of: find.text('Apple'),
      matching: find.byType(ListTile),
    );
    expect(
      asset(find.descendant(of: appleRow, matching: find.byType(Image))),
      ForgeProviderBrand.appleMarkBlackAsset,
    );
  });

  testWidgets("sign out: the sheet's erase choice reaches the callback", (
    tester,
  ) async {
    final choices = <bool>[];
    await tester.pumpWidget(
      page(
        ForgeAccountSettings(
          email: 'tim@example.com',
          onSignOut: ({required eraseLocal}) async => choices.add(eraseLocal),
        ),
      ),
    );
    await tester.tap(find.byKey(ForgeAccountSettings.signOutKey));
    await tester.pumpAndSettle();
    expect(find.byType(ForgeSignOutSheet), findsOneWidget);
    await tester.tap(find.byKey(ForgeSignOutSheet.cancelKey));
    await tester.pumpAndSettle();
    expect(choices, isEmpty);

    await tester.tap(find.byKey(ForgeAccountSettings.signOutKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ForgeSignOutSheet.confirmKey));
    await tester.pumpAndSettle();
    expect(choices, [false]);

    await tester.tap(find.byKey(ForgeAccountSettings.signOutKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ForgeSignOutSheet.eraseKey));
    await tester.pump();
    expect(find.text('Sign out and erase'), findsOneWidget);
    await tester.tap(find.byKey(ForgeSignOutSheet.confirmKey));
    await tester.pumpAndSettle();
    expect(choices, [false, true]);
  });

  testWidgets('delete opens the typed sheet and runs the action', (
    tester,
  ) async {
    var deletes = 0;
    await tester.pumpWidget(
      page(
        ForgeAccountSettings(
          email: 'tim@example.com',
          onSignOut: ({required eraseLocal}) async {},
          onDeleteAccount: () async {
            deletes++;
            return null;
          },
        ),
      ),
    );
    await tester.tap(find.byKey(ForgeAccountSettings.deleteKey));
    await tester.pumpAndSettle();
    expect(find.text('Delete your account?'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(ForgeConfirmSheet.confirmKey))
          .onPressed,
      isNull,
    );
    await tester.enterText(find.byKey(ForgeConfirmSheet.fieldKey), 'delete');
    await tester.pump();
    await tester.tap(find.byKey(ForgeConfirmSheet.confirmKey));
    await tester.pumpAndSettle();
    expect(deletes, 1);
    expect(find.byType(ForgeConfirmSheet), findsNothing);
  });

  testWidgets('busy disables the rows; errorText shows a card', (tester) async {
    await tester.pumpWidget(
      page(
        ForgeAccountSettings(
          email: 'tim@example.com',
          busy: true,
          errorText: 'Could not reach the server.',
          onLink: (_) {},
          onSignOut: ({required eraseLocal}) async {},
          onDeleteAccount: () async => null,
        ),
      ),
    );
    expect(find.byType(ForgeErrorCard), findsOneWidget);
    for (final key in [
      ForgeAccountSettings.signOutKey,
      ForgeAccountSettings.deleteKey,
      ForgeAccountSettings.linkGoogleKey,
    ]) {
      expect(tester.widget<ListTile>(find.byKey(key)).enabled, isFalse);
    }
  });

  testWidgets('showForgeSignOutSheet without erase is a plain confirm', (
    tester,
  ) async {
    ForgeSignOutChoice? result;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => FilledButton(
            onPressed: () async {
              result = await showForgeSignOutSheet(context, offerErase: false);
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byKey(ForgeSignOutSheet.eraseKey), findsNothing);
    await tester.tap(find.byKey(ForgeSignOutSheet.confirmKey));
    await tester.pumpAndSettle();
    expect(result, const ForgeSignOutChoice(eraseLocal: false));
  });
}
