# forge_ui showcase

Every `forge_ui` component, in light and dark, so you can see the brand
without cloning or running anything. The pictures on this page are the
showcase app's own golden-test images, so CI fails if they stop matching the
code.

The component shots use the **Violet** sample, which is what an app gets from
a seed color alone:

```dart
MaterialApp(
  theme: forgeTheme(seed: const Color(0xFF6B4EFF)),
  darkTheme: forgeTheme(
    seed: const Color(0xFF6B4EFF),
    brightness: Brightness.dark,
  ),
);
```

**On this page:** [Palette and tokens](#palette-and-tokens) ·
[Type](#type) · [Buttons](#buttons) · [Fields](#fields) ·
[Selection controls](#selection-controls) · [Gradient FAB](#gradient-fab) ·
[Capsules](#capsules) · [Settings group](#settings-group) · [Scrolling](#scrolling) ·
[Empty, error and loading states](#empty-error-and-loading-states) ·
[Confirm sheet](#confirm-sheet) · [Brand marks](#brand-marks) ·
[About and licences screens](#about-and-licences-screens) ·
[Other palettes](#other-palettes) · [Running it](#running-it)

## Palette and tokens

`forgeTheme` builds the `ColorScheme` from the seed and adds `ForgeTokens`,
the color roles Material has no slot for. Widgets read both from the theme
and never write a color themselves.

```dart
final c = context.colors; // Theme.of(context).colorScheme
final x = context.forge;  // ForgeTokens

Text('Row meta', style: TextStyle(color: x.textTertiary));
Divider(color: x.rowDivider);
```

The status roles are `warning`, `info` and `success`, each with an `onX`, and
`warningContainer`/`infoContainer` (plus `successContainer`) with their
`onXContainer`.

<p>
  <img src="test/goldens/components/palette_light.png" width="400" alt="Violet palette swatches, light">
  <img src="test/goldens/components/palette_dark.png" width="400" alt="Violet palette swatches, dark">
</p>

## Type

Three bundled families: Poppins for UI, Source Serif 4 for prose and asides,
JetBrains Mono for labels. The type scale is in the theme; `ForgeType` builds
one-off styles in each voice. `ForgeType.code` is JetBrains Mono as body text,
for identifiers, export keys, formulas, file paths and log lines.

```dart
Text('Title large, 22', style: context.text.titleLarge);
Text('Prose reads in the serif.', style: context.text.bodyLarge);

Text(
  'A serif italic aside.',
  style: ForgeType.serif(size: 13.5, italic: true, color: context.forge.textTertiary),
);

const ForgeMonoLabel('Mono label'); // uppercases its text
const ForgeMonoLabel('Mono label, emphasis', emphasis: true);

Text(
  'max_hp = base + (level - 1) * growth',
  style: ForgeType.code(color: context.colors.onSurface),
);
```

<p>
  <img src="test/goldens/components/type_light.png" width="400" alt="Type scale, light">
  <img src="test/goldens/components/type_dark.png" width="400" alt="Type scale, dark">
</p>

## Buttons

Plain Material buttons, styled by the theme: radius 8, filled at 50 high,
outlined at 48.

```dart
FilledButton(onPressed: save, child: const Text('Save changes'));

Row(
  children: [
    Expanded(child: OutlinedButton(onPressed: google, child: const Text('Google'))),
    const SizedBox(width: 12),
    Expanded(child: OutlinedButton(onPressed: apple, child: const Text('Apple'))),
  ],
);

TextButton(onPressed: forgot, child: const Text('Forgot password?'));
```

<p>
  <img src="test/goldens/components/buttons_light.png" width="400" alt="Buttons, light">
  <img src="test/goldens/components/buttons_dark.png" width="400" alt="Buttons, dark">
</p>

Those are phone sizes: a filled or outlined button stretches to its parent's
width, so one inside a bare `Row` throws. A mouse-driven app passes
`density: ForgeDensity.desktop` to `forgeTheme`, and every filled, outlined
and text button sizes to its label at 36 high, with tighter fields, search
bars and list tiles to match. Wrap a button in `Expanded` where it should
still fill a row.

```dart
MaterialApp(
  theme: forgeTheme(seed: seed, density: ForgeDensity.desktop),
  darkTheme: forgeTheme(
    seed: seed,
    brightness: Brightness.dark,
    density: ForgeDensity.desktop,
  ),
);
```

<p>
  <img src="test/goldens/components/buttons_desktop_light.png" width="400" alt="Buttons at desktop density, light">
  <img src="test/goldens/components/buttons_desktop_dark.png" width="400" alt="Buttons at desktop density, dark">
</p>

## Sign-in buttons

`ForgeSignInButton` draws "Continue with …" for a provider. Google's follows
Google's branding guidelines exactly (their colours from `ForgeProviderBrand`,
their official "G", Google Sans Medium, 40 high, pill): light or dark follows
the theme, or pass `theme: ForgeProviderButtonTheme.neutral`. Apple's
follows Apple's Human Interface Guidelines for Sign in with Apple, at the
same height and pill shape as Google's so the rows match on every platform:
black on a light theme, white on a dark one, or pass `appleStyle:
ForgeAppleButtonStyle.whiteOutline` (or `.black` / `.white`). It uses
Apple's own logo artwork, drawn as tall as the button, and its title at 43%
of the button's height, as the guidelines ask. The email button is an
ordinary outlined button. `busy` swaps the logo for a progress ring and
disables the button.

```dart
ForgeSignInButton(provider: ForgeSignInProvider.google, onPressed: signInWithGoogle);
ForgeSignInButton(provider: ForgeSignInProvider.apple, onPressed: signInWithApple);
ForgeSignInButton(
  provider: ForgeSignInProvider.apple,
  appleStyle: ForgeAppleButtonStyle.whiteOutline,
  onPressed: signInWithApple,
);
ForgeSignInButton(provider: ForgeSignInProvider.google, busy: true, onPressed: () {});
ForgeSignInButton(provider: ForgeSignInProvider.email, onPressed: showEmailForm);
```

<p>
  <img src="test/goldens/components/sign_in_light.png" width="400" alt="Sign-in buttons, light">
  <img src="test/goldens/components/sign_in_dark.png" width="400" alt="Sign-in buttons, dark">
</p>

## Sign-in panel and screen

`ForgeSignInPanel` is the whole sign-in surface: the provider buttons
(Google, then Apple) above an always-present email form that switches between **sign in**, **create an
account** and **forgot password**. Callbacks in, no auth logic: the app runs
the request and drives `busy` and `errorText` from the result. The panel
validates the address and (on create) an 8-character minimum itself, with
field-level errors on submit. A null `onGoogle` / `onApple` hides that
button; at least one is required. Embed it in your own screen, or use
`ForgeSignInScreen`, which adds the app bar and an optional "Not now".

```dart
ForgeSignInPanel(
  heading: 'Back up your notes',
  blurb: 'Sign in and they follow you to your next phone.',
  onGoogle: signInWithGoogle,
  onApple: signInWithApple,
  onEmailSignIn: (email, password) => auth.signInWithEmail(email, password),
  onEmailCreate: (email, password) => auth.signUpWithEmail(email, password),
  onForgotPassword: auth.sendPasswordReset,
  busy: state.isBusy,
  errorText: state.error,
);
```

<p>
  <img src="test/goldens/components/sign_in_panel_light.png" width="400" alt="Sign-in panel, light">
  <img src="test/goldens/components/sign_in_panel_dark.png" width="400" alt="Sign-in panel, dark">
</p>
<p>
  <img src="test/goldens/sign_in_violet_light.png" width="300" alt="Sign-in screen, light">
  <img src="test/goldens/sign_in_violet_dark.png" width="300" alt="Sign-in screen, dark">
</p>

## Account settings

`ForgeAccountSettings` is the shared account page body. Signed out (`email`
null) it shows `signedOut`, usually a `ForgeSignInPanel`. Signed in: the
email, a username field saved on Done or blur, the linked sign-in methods
with "Link Google" / "Set a password" rows when they apply (`onLink`
receives the provider; pass `linkable: {google, apple}` to offer "Link
Apple" too, since Google alone is the default), a slot for the
app's backup status, then Sign out and Delete account. The two destructive
rows open the shared sheets themselves: `onSignOut` gets the "Also erase
this phone" choice from `showForgeSignOutSheet`, and `onDeleteAccount` runs
inside the typed confirmation sheet (return null on success, a message to
keep it open). The app's own profile header goes above the widget.

```dart
ForgeAccountSettings(
  email: session.email,
  username: account?.username,
  onUsernameChanged: accounts.setUsername,
  linked: [for (final i in session.identities) ForgeLinkedSignIn(provider: map(i.provider), email: i.email)],
  onLink: (provider) => auth.link(provider),
  linkable: const {ForgeSignInProvider.google, ForgeSignInProvider.apple},
  onSetPassword: () => context.push('/account/set-password'),
  status: BackupStatusRow(),
  onSignOut: ({required eraseLocal}) => signOut(eraseLocal),
  onDeleteAccount: () async => (await accounts.deleteAccount()) is ForgeFailed ? "Couldn't reach the server." : null,
  signedOut: ForgeSignInPanel(/* … */),
);
```

<p>
  <img src="test/goldens/components/account_settings_light.png" width="400" alt="Account settings, light">
  <img src="test/goldens/components/account_settings_dark.png" width="400" alt="Account settings, dark">
</p>

## Email screens

`ForgeCheckEmailScreen` is the waiting state after a sign-up
(`ForgeEmailPurpose.confirm`) or a reset request (`ForgeEmailPurpose.reset`):
the address the mail went to, "Send again" on a cooldown that starts the
moment the screen opens, "Use a different address" and Done.
`ForgeSetPasswordScreen` is the form the app shows when it opens from a
reset link (or for "Set a password" on a Google-only account): two fields
that must match and reach eight characters. Both take `busy` and
`errorText` from the app.

```dart
ForgeCheckEmailScreen(
  email: email,
  purpose: ForgeEmailPurpose.confirm,
  onResend: () => auth.resendConfirmation(email),
  onChangeEmail: () => context.pop(),
  onDone: () => context.go('/account'),
);

ForgeSetPasswordScreen(onSubmit: auth.updatePassword, busy: saving);
```

<p>
  <img src="test/goldens/check_email_violet_light.png" width="300" alt="Check your email, light">
  <img src="test/goldens/check_email_violet_dark.png" width="300" alt="Check your email, dark">
  <img src="test/goldens/set_password_violet_light.png" width="300" alt="New password, light">
  <img src="test/goldens/set_password_violet_dark.png" width="300" alt="New password, dark">
</p>

## Fields

`ForgeBoxedField` is the theme's outlined text field with its mono label
outside the box. A `SearchBar` picks up the pill shape from the theme.

```dart
ForgeBoxedField(
  label: 'Display name',
  hint: 'What to call you',
  controller: name,
);

ForgeBoxedField(
  label: 'Email',
  hint: 'you@example.com',
  keyboardType: TextInputType.emailAddress,
  errorText: 'That is not an email address.',
);

const SearchBar(hintText: 'Search');
```

<p>
  <img src="test/goldens/components/fields_light.png" width="400" alt="Text fields, light">
  <img src="test/goldens/components/fields_dark.png" width="400" alt="Text fields, dark">
</p>

## Selection controls

Material's `FilterChip`, `SegmentedButton` and `Slider`, styled by the theme.
A `Switch` is styled the same way; see it in the settings group below.

```dart
FilterChip(
  label: const Text('Recent'),
  selected: recent,
  onSelected: (on) => setState(() => recent = on),
);

SegmentedButton<String>(
  showSelectedIcon: false,
  segments: const [
    ButtonSegment(value: 'List', label: Text('List')),
    ButtonSegment(value: 'Grid', label: Text('Grid')),
  ],
  selected: {view},
  onSelectionChanged: (s) => setState(() => view = s.first),
);

Slider(value: volume, onChanged: (v) => setState(() => volume = v));
```

<p>
  <img src="test/goldens/components/selection_light.png" width="400" alt="Chips, segmented toggle and slider, light">
  <img src="test/goldens/components/selection_dark.png" width="400" alt="Chips, segmented toggle and slider, dark">
</p>

## Gradient FAB

`ForgeFab` is the one gradient button in an app, for its single main action.
It looks the same in every palette, because the forge gradient is the brand.

```dart
Scaffold(
  floatingActionButton: ForgeFab(
    label: 'New entry',
    onPressed: create,
  ),
);
```

<p>
  <img src="test/goldens/components/main_action_light.png" width="400" alt="Gradient FAB, light">
  <img src="test/goldens/components/main_action_dark.png" width="400" alt="Gradient FAB, dark">
</p>

## Capsules

`ForgeTagCapsule` labels a thing; `ForgeStatusCapsule` reports a state. Both
uppercase their text. A status capsule has four tones: neutral, success,
warning and info; `active: true` is the older spelling of the success tone.

```dart
const ForgeTagCapsule('Neutral');
const ForgeTagCapsule('Emphasis', tone: ForgeCapsuleTone.emphasis);

const ForgeStatusCapsule('Connected', tone: ForgeStatusTone.success);
const ForgeStatusCapsule('Low mana', tone: ForgeStatusTone.warning);
const ForgeStatusCapsule('Tip', tone: ForgeStatusTone.info);
const ForgeStatusCapsule('Not connected');
```

The row of tinted banners under the capsules reads the same container roles.

<p>
  <img src="test/goldens/components/capsules_light.png" width="400" alt="Tag and status capsules, light">
  <img src="test/goldens/components/capsules_dark.png" width="400" alt="Tag and status capsules, dark">
</p>

## Settings group

`ForgeSettingsGroup` is a mono label over a bordered card whose rows are
separated by dividers. The rows are ordinary `ListTile`s.

```dart
ForgeSettingsGroup(
  label: 'Account',
  children: [
    ListTile(
      title: const Text('Google'),
      subtitle: const Text('you@example.com'),
      trailing: const ForgeStatusCapsule('Connected', active: true),
    ),
    SwitchListTile(
      title: const Text('Notifications'),
      subtitle: const Text('Only the ones that matter'),
      value: notifications,
      onChanged: (v) => setState(() => notifications = v),
    ),
    ListTile(
      title: const Text('About'),
      trailing: HeroIcon(HeroIcons.chevronRight, size: 18, color: context.forge.textTertiary),
      onTap: openAbout,
    ),
  ],
);
```

<p>
  <img src="test/goldens/components/settings_group_light.png" width="400" alt="Settings group, light">
  <img src="test/goldens/components/settings_group_dark.png" width="400" alt="Settings group, dark">
</p>

## Scrolling

`forgeTheme` themes the scrollbar thumb from the palette (`textGhost`, `textTertiary` on hover or drag). Under `ForgeDensity.desktop` the thumb stays showing; on touch it fades out as Material does.

<p>
  <img src="test/goldens/components/scrolling_desktop_light.png" width="400" alt="Scrolling list with scrollbar, desktop density, light">
  <img src="test/goldens/components/scrolling_desktop_dark.png" width="400" alt="Scrolling list with scrollbar, desktop density, dark">
</p>

## Empty, error and loading states

```dart
ForgeEmptyState(
  icon: const HeroIcon(HeroIcons.documentText),
  title: 'Nothing here yet',
  aside: "It isn't going to write itself.",
  action: FilledButton(onPressed: start, child: const Text('Start one')),
);
```

<p>
  <img src="test/goldens/components/empty_state_light.png" width="400" alt="Empty state, light">
  <img src="test/goldens/components/empty_state_dark.png" width="400" alt="Empty state, dark">
</p>

```dart
ForgeErrorCard(
  message: "Couldn't reach the server.",
  onRetry: reload, // null hides the button
);
```

<p>
  <img src="test/goldens/components/error_light.png" width="400" alt="Error card, light">
  <img src="test/goldens/components/error_dark.png" width="400" alt="Error card, dark">
</p>

```dart
const ForgeSkeletonList(); // three shimmering rows; pass count for more
```

<p>
  <img src="test/goldens/components/loading_light.png" width="400" alt="Loading skeleton, light">
  <img src="test/goldens/components/loading_dark.png" width="400" alt="Loading skeleton, dark">
</p>

## Confirm sheet

A bottom sheet that resolves to `true` on confirm and `false` on cancel or
dismiss. It is destructive by default; pass `destructive: false` for a plain
confirmation.

```dart
final confirmed = await showForgeConfirmSheet(
  context,
  title: 'Delete your account?',
  aside: 'Everything goes with it. Just saying.',
  confirmLabel: 'Delete',
);
if (confirmed) deleteAccount();
```

<p>
  <img src="test/goldens/components/confirm_sheet_light.png" width="400" alt="Destructive confirm sheet, light">
  <img src="test/goldens/components/confirm_sheet_dark.png" width="400" alt="Destructive confirm sheet, dark">
</p>

The top card is the sheet's content; the buttons under it open the real
sheet in the running app.

The typed variant guards the irreversible: `typeToConfirm` keeps the
destructive button disabled until the user types the word (case-insensitive
unless `caseSensitive: true`), and `onConfirmAsync` runs the action inside
the sheet, showing progress and refusing dismissal while it runs. Return
`null` to close with `true`; return a message to keep the sheet open with
that message under the field.

```dart
final deleted = await showForgeConfirmSheet(
  context,
  title: 'Delete your account?',
  aside: 'Your notes stay on this phone unless you erase them too.',
  confirmLabel: 'Delete account',
  typeToConfirm: 'DELETE',
  onConfirmAsync: () async {
    final result = await core.accounts.deleteAccount();
    return result is ForgeAuthFailure ? "Couldn't reach the server." : null;
  },
);
```

## Brand marks

The TK ForgeWorks mark in its brand colors, the same mark in one tint, a
forge-gradient badge of the kind an app puts its own glyph on, and the forge
strip. These colors come from `ForgeBrand` and do not change with the theme.

```dart
const ForgeWorksMark(size: 48);
ForgeWorksMark(size: 48, color: context.forge.textTertiary);

const DecoratedBox(
  decoration: BoxDecoration(gradient: ForgeBrand.forgeStrip),
);
```

<p>
  <img src="test/goldens/components/brand_light.png" width="400" alt="Brand marks, light">
  <img src="test/goldens/components/brand_dark.png" width="400" alt="Brand marks, dark">
</p>

## About and licences screens

Both are full screens. Every link is a callback the app wires to its own URL
launcher or router, and a null callback leaves that row out.

```dart
ForgeAboutScreen(
  appName: 'Showcase',
  version: '0.1.0',
  badge: const AppBadge(size: 64),
  blurb: 'One paragraph in the app\'s voice.',
  footnote: 'Nothing here leaves this device.',
  onSendFeedback: openFeedbackScreen,     // the app's own screen
  onOpenWebsite: openSite,
  onOpenPrivacyPolicy: openPrivacyPolicy, // required
  onOpenDeleteAccount: openDeletionPage,  // null in an app with no accounts
  onOpenLicenses: () => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => licenses),
  ),
  floatingActionButton: feedbackButton, // optional; the list clears it
);

ForgeLicensesScreen(
  appName: 'Showcase',
  licenseName: 'Apache License 2.0',
  sourceLabel: 'github.com/tkforgeworks/forge-ui',
  onOpenSource: openRepository,
  footnote: 'The TK ForgeWorks mark is all rights reserved.',
);
```

<p>
  <img src="test/goldens/about_violet_light.png" width="200" alt="About screen, light">
  <img src="test/goldens/about_violet_dark.png" width="200" alt="About screen, dark">
  <img src="test/goldens/licences_violet_light.png" width="200" alt="Licences screen, light">
  <img src="test/goldens/licences_violet_dark.png" width="200" alt="Licences screen, dark">
</p>

## Other palettes

The same components under the other three samples. Teal and Ember are seeds
(Teal also passes an `accent`). Cream & amber is a designed palette: the app
passes its own `colorScheme` and `tokens` to `forgeTheme`, and the brand's
type, shapes and component themes apply on top.

### Teal

<p>
  <img src="test/goldens/palettes/teal_palette_light.png" width="400" alt="Teal palette, light">
  <img src="test/goldens/palettes/teal_palette_dark.png" width="400" alt="Teal palette, dark">
</p>
<p>
  <img src="test/goldens/palettes/teal_buttons_light.png" width="400" alt="Teal buttons, light">
  <img src="test/goldens/palettes/teal_buttons_dark.png" width="400" alt="Teal buttons, dark">
</p>

### Ember

<p>
  <img src="test/goldens/palettes/ember_palette_light.png" width="400" alt="Ember palette, light">
  <img src="test/goldens/palettes/ember_palette_dark.png" width="400" alt="Ember palette, dark">
</p>
<p>
  <img src="test/goldens/palettes/ember_buttons_light.png" width="400" alt="Ember buttons, light">
  <img src="test/goldens/palettes/ember_buttons_dark.png" width="400" alt="Ember buttons, dark">
</p>

### Cream & amber (designed)

<p>
  <img src="test/goldens/palettes/cream_amber_palette_light.png" width="400" alt="Cream and amber palette, light">
  <img src="test/goldens/palettes/cream_amber_palette_dark.png" width="400" alt="Cream and amber palette, dark">
</p>
<p>
  <img src="test/goldens/palettes/cream_amber_buttons_light.png" width="400" alt="Cream and amber buttons, light">
  <img src="test/goldens/palettes/cream_amber_buttons_dark.png" width="400" alt="Cream and amber buttons, dark">
</p>

<details>
<summary>The whole gallery in each palette</summary>

Light:

<p>
  <img src="test/goldens/gallery_violet_light.png" width="200" alt="Whole gallery, Violet, light">
  <img src="test/goldens/gallery_teal_light.png" width="200" alt="Whole gallery, Teal, light">
  <img src="test/goldens/gallery_ember_light.png" width="200" alt="Whole gallery, Ember, light">
  <img src="test/goldens/gallery_cream_amber_light.png" width="200" alt="Whole gallery, Cream and amber, light">
</p>

Dark:

<p>
  <img src="test/goldens/gallery_violet_dark.png" width="200" alt="Whole gallery, Violet, dark">
  <img src="test/goldens/gallery_teal_dark.png" width="200" alt="Whole gallery, Teal, dark">
  <img src="test/goldens/gallery_ember_dark.png" width="200" alt="Whole gallery, Ember, dark">
  <img src="test/goldens/gallery_cream_amber_dark.png" width="200" alt="Whole gallery, Cream and amber, dark">
</p>

</details>

## Running it

```sh
flutter run -d linux      # or an Android device
```

Open the drawer to switch palette; the sun/moon button switches brightness,
and the desktop/phone button next to it switches between touch and desktop
density.

## Golden tests

Every picture above is a golden image under `test/goldens/`: the whole
gallery for each palette and brightness, each gallery section on its own
(`components/` and `palettes/`, rendered at 2x), and the about and licences
screens. CI compares them on every push as the `showcase / ci` job.

```sh
flutter test                      # compare against the committed images
flutter test --update-goldens     # after an intended visual change
```

Look at the regenerated images before committing them: they are the review
of the change, and they are what this page shows. A new gallery section goes
in `gallerySections` in `lib/gallery.dart` and gets a heading here.
