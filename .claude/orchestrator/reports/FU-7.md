# Report: FU-7 Apple sign-in button and the three-provider panel

Branch `v0.3.0/FU-7-apple-sign-in-button`, working tree only. No commits, pushes or Jira/GitHub writes. All done checks pass (last lines at the end).

## Read this first: the logo licence

The brief's requirement 3 points at Apple's design resources page. That page serves the Sign in with Apple artwork as `https://devimages-cdn.apple.com/design/resources/download/Logo-Sign-in-with-Apple.dmg` (SVG, PDF and PNG, logo-only and left-aligned, black and white). I used those SVGs. The DMG also contains **`Apple Design Resources License.rtf` (LM1006, 1/20/2021)**, which on its face says the resources are "solely for creating mock-ups of user interfaces ... that run only on Apple's macOS, iOS, watchOS and/or tvOS" and "You may not embed the Apple Design Resources in any software programs".

Apple's HIG for Sign in with Apple (fetched 2026-12-07) says the opposite for this artwork. It describes the downloadable logo files as the artwork for custom buttons: "Use only the logo artwork downloaded from Apple Design Resources; never create a custom Apple logo". It also says "You can offer Sign in with Apple in every version of your app or website across all platforms — including non-Apple platforms". So the boilerplate licence and the HIG conflict, and the HIG is the more specific instruction for this artwork. I went ahead because the brief's stop condition is "cannot obtain the official asset", and I could obtain it. Whether to ship it is still a licensing decision for you or Tim, not me. If the answer is no, the alternative is Apple's CDN (`https://appleid.cdn-apple.com/appleid/button/logo?color=black&size=40&scale=N`). It serves only PNG logo-only *buttons*: a rounded square with the glyph, no SVG and no left-aligned art. It ships with no licence file. I probed it and did not use it.

A second, smaller point: the HIG's "Creating a custom Sign in with Apple button" section names "iOS, macOS, or the web". Android and Linux desktop are not mentioned. The brief wants the same button on every platform. Apple's own route on Android is the web flow, whose JS button looks the same. I flag it but did not branch.

## Per-file changes

- `lib/src/theme/forge_provider_brand.dart`
  - Class doc now cites Apple's HIG rules.
  - New Apple constants:
    - colours `appleBlack`, `appleWhite`, `appleOutline`
    - assets `appleLogoBlackAsset`, `appleLogoWhiteAsset` (left-aligned Medium) and `appleMarkBlackAsset`, `appleMarkWhiteAsset` (logo-only)
    - `appleHeight = googleHeight` (40)
    - `appleLogoWidth = 31 * 40 / 44` (the logo file's width at 40 high)
    - `applePaddingBeforeLogo = 8`: puts the Apple glyph's centre at 22 px, the same as the Google "G"'s centre
    - `appleFamily = googleFamily`
    - `appleTitleSize = 17`
    - `applePaddingAfterText = 20`
  - New enum `ForgeAppleButtonStyle { auto, black, white, whiteOutline }`, next to `ForgeProviderButtonTheme`.
- `lib/src/widgets/forge_sign_in_button.dart`
  - Reservation removed: no assert, no `UnsupportedError`; the enum and class docs are updated.
  - New `appleStyle` parameter. `auto` draws black on a light theme and white on a dark one, mirroring Google's `theme`, and can be overridden the same way.
  - The pill (Semantics, 0.62 disabled fade, Material, stadium, InkWell, centred Row) is now a shared private `_brandButton`, used by both Google and Apple.
    - Google's children are unchanged. Its pixels are unchanged too: the `buttons_*`, `sign_in_<sample>_*` screen and palette goldens all still match.
  - Apple row, in order:
    - 8 px inset
    - Apple's left-aligned Medium logo file in a box `appleLogoWidth` × 40, fit by height
    - the title in Google Sans Flex Medium 17
    - 20 px trailing space
  - Logo and title are white on black, or black on white.
  - Busy: a 16 px ring in the logo colour, centred in the logo slot. As with Google, it disables the button.
  - The `label` doc lists the three titles Apple allows.
- `lib/src/widgets/forge_sign_in_panel.dart`
  - Doc comments only: the fixed order Google → Apple → email, the same everywhere; `onApple` is no longer "reserved".
  - The code already rendered Apple between Google and the form and passed `busy` through, as the brief said.
- `lib/src/widgets/forge_account_settings.dart`
  - New key `linkAppleKey` and a "Link Apple" row after "Link Google". It shows when `onLink` is set and Apple isn't linked, and calls `onLink(ForgeSignInProvider.apple)`. Its subtitle is "Sign in with either from now on", the same as Google's.
  - `_hasGoogle`/`_hasEmail` became a single `_has(provider)`. Google's behaviour is unchanged.
  - `_ProviderIcon(apple)` was a HeroIcon `devicePhoneMobile` placeholder. It is now Apple's logo-only artwork on a circular disc: a white logo on a black disc in a light theme, black on white in a dark theme. The HIG allows masking logo-only art to a circle and forbids showing the glyph without its padding.
- `assets/brand/providers/`
  - 4 new files at 1x plus `2.0x/`, `3.0x/` and `4.0x/` variants, 16 PNGs in all: `apple_logo_black.png`, `apple_logo_white.png` (29×40 at 1x) and `apple_mark_black.png`, `apple_mark_white.png` (24×24 at 1x).
  - `_black` means a black logo, used on the white button styles.
- `pubspec.yaml`: the comment on the existing `assets/brand/providers/` entry now mentions Apple. The directory entry already covers the new files, so no new entry was needed.
- `NOTICE`: an Apple entry after Google's. It lists the files, says the Apple logo is a trademark of Apple Inc. used only on the Sign in with Apple button and to mark an Apple sign-in method as Apple's HIG directs, names the source (DMG and HIG URLs) and what was done to the files, and states all rights reserved by Apple, not covered by Apache-2.0.
- `README.md`: the component table row names `ForgeAppleButtonStyle` and says "Apple to Apple's" rules.
- `example/lib/gallery.dart`
  - "Sign in" section: added Apple (auto), Apple (`whiteOutline`) and Apple busy.
  - "Sign-in panel" section: added `onApple`.
  - Account settings already passes `onLink`, so the new "Link Apple" row now appears there.
- `example/README.md`: the Sign-in buttons prose and code cover Apple and drop "reserved"; the panel prose and code add `onApple`; the account prose names "Link Apple"; the `onLink` example passes the provider.
- Tests:
  - `test/sign_in_button_test.dart` adds:
    - light → black fill, no stroke, white logo asset, Google Sans Flex w500 17, 40 high, logo box 28.18×40, tap
    - dark → white fill and black logo; the `whiteOutline`, `black`-on-dark and `white` overrides
    - Apple busy: ring in the ink colour, no image, taps ignored
    - Google and Apple with a null `onPressed`: no tap, 0.62 opacity, semantics disabled
  - `test/sign_in_button_test.dart` replaces "Apple is reserved" with a check that the label is "Continue with Apple".
  - `test/sign_in_panel_test.dart`:
    - Google above Apple above the email field, both rows the same size and 40 high
    - Apple tap, and busy ignores the Apple tap
    - a null `onApple` hides it; Apple alone satisfies the one-provider assert
    - the `_panel` helper gained `apple:`; it previously set `onApple` only when `google: false`, and no test used that.
  - `test/account_settings_test.dart`:
    - Link Apple shown, using the white-on-black mark asset
    - Link Apple and Link Google pass their providers; busy blocks the tap
    - no `onLink` hides both rows
    - with Apple linked, no Link Apple, Link Google still shown, and the linked row has the dark-theme black mark
  - `test/no_hardcoded_colors_test.dart`: doc comment only (Google *and Apple*). The allow list is unchanged.

## The asset

- Source: `https://devimages-cdn.apple.com/design/resources/download/Logo-Sign-in-with-Apple.dmg`, linked from `https://developer.apple.com/design/resources/` ("Sign in with Apple"). Unpacked with `7z` in a fresh scratch directory and inspected before use.
- Files used:
  - `Sign in with Apple - Left Aligned/SVG/Logo - SIWA - Left-aligned - {Black,White} - Medium.svg`: 31×44 artboard, glyph y 10.5–29.5
  - `Sign in with Apple - Logo Only/SVG/Logo - SIWA - Logo-only - {Black,White}.svg`: 56×56 artboard; I used its 44×44 button square (viewBox `6 6 44 44`), which is exactly what Apple's own 44 pt PNG of that file contains.
- Format shipped: RGBA PNG at 1x–4x. There is no SVG renderer in the package (`flutter_svg` is absent; Google's "G" is PNG), and the brief said to render the Apple logo the same way as the Google one.
- How the PNGs were made:
  - Rendered with librsvg (`magick rsvg:`).
  - The only change to the SVGs is dropping the artboard's solid background `<rect>`. An opaque rectangle the colour of the fill would hide the InkWell ripple and hover ink, and the HIG's own examples treat that background as added "for visibility". Geometry, padding and colours are untouched.
  - Heights are exact (40·s, or 24·s for the mark). Widths round up to the next whole pixel by widening the canvas on the trailing edge only: never cropped, never padded vertically. The widget draws the logo at its exact logical width and clips that transparent sliver.
  - Recipe script (scratch, not in the repo): `/tmp/claude-1000/-home-tkforgeworks-projects-forge-ui/3dcb9aeb-8ce0-4069-92e8-a944e607788d/scratchpad/tools/render_apple.py`. Copy it into the repo if you want it kept; `assets/fonts/LICENSES.md` holds the font recipes.
- Which logo size: Medium is the proportion of Apple's own button. The glyph is 43% of the height, about 17 px of a 40 px button, against Google's 20 px "G" box. Large (55%, 22 px) would come closer to the "G" if you'd rather match logo sizes, as the HIG suggests: swap the two SVGs and `appleLogoWidth` (39/44).

## Wording and font choices

- **Title**: "Continue with Apple", from `labelFor`, the same verb as Google's "Continue with Google". It is one of Apple's three permitted titles. `label` can still override it, and the doc names the allowed titles.
- **Font family**: Google Sans Flex Medium, as the brief says (the HIG "prefers" the system font but explicitly allows a custom title font and weight). This conflicts with the locked line in `.claude/CLAUDE.md` that Google Sans Flex is "for the Google button label only" (see the CLAUDE.md lines below). It is the single constant `ForgeProviderBrand.appleFamily`; set it to `ForgeType` Poppins if you'd rather keep that rule.
- **Font size 17, not Google's 14.** The HIG says: "Regardless of the font you choose, the title and button height of your custom button need to use the same proportions that the system uses ... the title's font size would be 43% of the button's height". At 40 high that gives 17.2, which rounds to 17. The rows match in height, shape and treatment, but Apple's title is visibly larger in the goldens. Dropping it to 14 would match Google but break that HIG rule; App Review evaluates custom buttons.
- **Shape and size**: a stadium like Google's (the HIG allows any corner radius, including a capsule) and 40 high (the HIG minimum is 30). When sized to its label, the button is about 220 px wide with the real font (the HIG minimum is 140). The trailing 20 px is above 8% of that width (17.6), measured from the golden: the title is about 164 px wide. In the panel the buttons fill the width and the content is centred, so the margin is much larger. A unit test can't check this: flutter_test's font draws every glyph 1 em wide.
- **Outline style**: a 1 px black stroke, `appleOutline`.

## Goldens

Changed, all intended:

- `example/test/goldens/components/sign_in_light.png`, `sign_in_dark.png`: the "Sign in" section gains Apple auto (black in light, white in dark), Apple `whiteOutline` and Apple busy. These are the button goldens, light and dark.
- `example/test/goldens/components/sign_in_panel_light.png`, `sign_in_panel_dark.png`: the panel now shows Google → Apple → email. These are the three-provider panel goldens.
- `example/test/goldens/components/account_settings_light.png`, `account_settings_dark.png`: a new "Link Apple" row with the Apple mark (the showcase passes `onLink` and links only email).
- `example/test/goldens/gallery_{violet,teal,ember,cream_amber}_{light,dark}.png` (8 files): the whole-gallery images, which change because the three sections above grew.

No new golden files were added. The button and panel coverage lives in the existing section goldens.

Unchanged, and they double as checks:

- `components/buttons_*`, `buttons_desktop_*` and `palettes/*`: Google's refactor onto `_brandButton` is pixel-identical.
- `sign_in_{violet,cream_amber}_*` screen goldens: they pass only `onGoogle`, so the Google-only panel is unchanged.
- All other screen goldens.

**Pre-existing, not fixed (out of scope):** the gallery goldens' 412×5100 canvas, described in `showcase_golden_test.dart` as "tall enough to hold the whole gallery", already cut off the bottom "Screens" / "Email screens" sections before this change. The about 400 px added here push "Confirm sheet" partly off too. Raising `gallerySize` belongs in `example/test/showcase_golden_test.dart`, which the brief doesn't list. Say if you want it.

## Requirements not fully met / things to decide

1. Licence conflict between the DMG's licence and the HIG (above). It's your or Tim's decision whether the Apple PNGs ship.
2. HIG custom-button scope names iOS, macOS and the web, not Android or desktop (above).
3. **Behaviour change for current consumers on re-pin.** Every app that passes `onLink` gets a "Link Apple" row automatically, as the brief specifies. cheesy-scribe passes `onLink`, so on Android it will offer Link Apple as soon as it re-pins, whether or not FC-14 and its Apple setup are ready. Its account golden will change too. If that should be opt-in, the obvious shape is `linkable: {google, apple}` or an `onLinkApple`-style split. I didn't add one, since the brief says otherwise.
4. Title size 17 against Google's 14, and Google Sans Flex on Apple's button: both covered above.

## CLAUDE.md lines to update (`.claude/CLAUDE.md`)

- Architecture, the color-rule exceptions: "from v0.2 **`ForgeProviderBrand`**: the fill, stroke and text colors Google mandates ..." should add "and from v0.3 Apple's (`#000000` / `#FFFFFF`, black outline)".
- Fonts: "Google Sans Flex ... for the Google button label only" should become "for the Google and Apple button labels" (or keep the rule and set `appleFamily` to Poppins).
- Fonts and assets paragraph: add the Apple logo. It comes from Apple's Sign in with Apple artwork (DMG on Apple Design Resources), left-aligned Medium and logo-only SVGs rendered to PNG at 1x–4x with the background rect dropped. It is all rights reserved by Apple and listed in `NOTICE`, and has the same `errorBuilder` caveat in package tests.
- Release scope: "Apple's button is reserved for the first iOS app" should become "`ForgeSignInProvider.apple` / Apple's button shipped in v0.3.0 (FU-7), on every platform; `ForgeAppleButtonStyle`; account settings offers Link Apple (`linkAppleKey`)".
- The paragraph "A null `onGoogle` / `onApple` callback hides that sign-in button": add that the order is fixed (Google, Apple, email form).
- Current status / Next actions: v0.3.0 (`v0.3.0/main`) and FU-7. The header still says the current release branch is `v0.2.2/main`.

## Done checks (repo root, `PATH` with `~/fvm/versions/3.47.5/bin`)

```
$ dart format --output=none --set-exit-if-changed .
Formatted 45 files (0 changed) in 0.35 seconds.
$ flutter analyze
No issues found! (ran in 14.3s)
$ flutter test --concurrency=4
00:12 +99: All tests passed!
$ (cd example && flutter analyze)
No issues found! (ran in 6.8s)
$ (cd example && flutter test --concurrency=4)      # extra: showcase goldens
00:22 +40: All tests passed!
$ git status --short
 M NOTICE
 M README.md
 M example/README.md
 M example/lib/gallery.dart
 M example/test/goldens/components/{account_settings,sign_in,sign_in_panel}_{light,dark}.png
 M example/test/goldens/gallery_{cream_amber,ember,teal,violet}_{light,dark}.png
 M lib/src/theme/forge_provider_brand.dart
 M lib/src/widgets/forge_account_settings.dart
 M lib/src/widgets/forge_sign_in_button.dart
 M lib/src/widgets/forge_sign_in_panel.dart
 M pubspec.yaml
 M test/account_settings_test.dart
 M test/no_hardcoded_colors_test.dart
 M test/sign_in_button_test.dart
 M test/sign_in_panel_test.dart
?? .claude/orchestrator/
?? assets/brand/providers/{,2.0x/,3.0x/,4.0x/}apple_{logo,mark}_{black,white}.png   (16 files)
```

The golden paths are brace-collapsed here; git lists them one per line. There are no lockfile changes: `example/pubspec.lock` was restored, and the root `pubspec.lock` is gitignored. The `example/test/failures/` diff images from the first, pre-update golden run were deleted.

## Follow-up

The three requested changes are done. A fourth, unrequested change was needed to get stable goldens; it is explained under 4 below. Same ground rules: working tree only, no commits or pushes, no Jira.

### 1. Link Apple is opt-in

- `ForgeAccountSettings` gains `linkable` (`Set<ForgeSignInProvider>`, default `const {ForgeSignInProvider.google}`).
  - A "Link …" row shows only when `onLink` is set, the provider is in `linkable`, and the provider isn't linked yet. The logic is a private `_offerLink(provider)`.
  - Rows keep a fixed order: Google, then Apple, whatever the set's iteration order.
  - With the default, re-pinning changes nothing for current apps. The same rows show as on v0.2: Link Google only.
- **Email in the set is ignored, not asserted.** The constructor is `const`, and `linkable.contains(...)` is not a potentially-constant expression, so an initializer assert would not compile. Email is linked through `onSetPassword` ("Set a password"), and the `linkable` doc says so.
- The showcase passes `linkable: {google, apple}`, so the account golden is unchanged from round 1. `example/README.md` names `linkable` in the prose and the code sample.
- New test `Link Apple is opt-in: Google alone by default` in `test/account_settings_test.dart`. It covers:
  - the default: Link Google shown, no Link Apple
  - `{apple}` only: Link Apple shown, no Link Google
  - `ForgeSignInProvider.values.toSet()`: exactly two Link rows, no "Link Email"
- The existing "Link Apple" test now passes `linkable: {google, apple}`.

### 2. Gallery truncation fixed

- `example/test/showcase_golden_test.dart`: `gallerySize` goes from `Size(412, 5100)` to `Size(412, 5800)`.
  - Measured first: with a 5100 canvas the gallery `ListView` had a 5044 viewport and a `maxScrollExtent` of 675.6, the same for all 4 samples × 2 modes. It needs 5776; 5800 leaves 24 px.
- The bottom "Confirm sheet", "Screens" (About / Licences / Sign in) and "Email screens" (Check email / New password) sections are now fully visible. I checked the bottom crops of `gallery_violet_light.png` and `gallery_ember_dark.png`.

### 3. PNG recipe kept

- `tool/render_apple_logos.py` (new, executable). Its header records:
  - the Apple Design Resources page
  - the DMG URL `https://devimages-cdn.apple.com/design/resources/download/Logo-Sign-in-with-Apple.dmg` and the download date
  - how to unpack it (`7z x`)
  - the four SVG file names and which output each makes
  - exactly what is changed: only the background `<rect>` is dropped; the logo-only file uses viewBox `6 6 44 44`; fractional widths are widened on the trailing edge only
  - usage and requirements
- `NOTICE`: the Apple entry now ends "the recipe is tool/render_apple_logos.py".
- Why not a README beside the assets: `pubspec.yaml` bundles the whole `assets/brand/providers/` directory, so a README there would ship inside every app.
- I re-ran the script from the unpacked DMG into scratch. `magick compare -metric AE` gives 0 differing pixels for all 16 PNGs against the files in `assets/`.

### 4. Unrequested change: image-aware `settle()` in the golden test

- **What went wrong:** after the size change, the first full run failed `gallery: Violet, dark`. Isolated re-runs gave 1654, 70 and 1654 px diffs. The test image was missing the Google "G" and Apple logos; the stored image had them.
- **Cause:** raster assets decode off the fake clock, and the five fixed frames in `settle()` don't always cover them. There are now six provider-logo images in the gallery, against three Google "G"s before. My round-1 `gallery_violet_light.png` had in fact been captured without logos. It passed the round-1 checks only because the same capture was compared against itself.
- **Fix:** after its five frames, `settle()` now runs `precacheImage` on every on-screen `Image` inside `runAsync` and pumps once more. The doc comment explains why.
- I regenerated with the fix. Every file other than the 8 gallery goldens is byte-identical to the round-1 goldens, so the fix doesn't move any component, palette or screen golden. All 8 gallery goldens contain the "G"'s blue (188–220 px each).
- Three consecutive runs of the showcase suite then passed with no `--update-goldens`, plus the done-check run below.
- This edits the test harness beyond the `gallerySize` line you asked for. Revert the `settle` hunk if you'd rather handle it separately, but expect flaky gallery goldens in CI without it.

### Goldens changed in this round

The 8 `example/test/goldens/gallery_{violet,teal,ember,cream_amber}_{light,dark}.png`, now 412×5800. Every other golden is byte-identical to round 1. Overall since HEAD, the changed set is the same as the main report's list.

### CLAUDE.md, additional line

- Release scope (account settings): "Link Apple" is opt-in through `ForgeAccountSettings.linkable`, default `{google}`.
- This supersedes item 3 under "Requirements not fully met" above.

### Done checks (repo root, `PATH` with `~/fvm/versions/3.47.5/bin`)

```
$ dart format --output=none --set-exit-if-changed .
Formatted 45 files (0 changed) in 0.23 seconds.
exit 0
$ flutter analyze
No issues found! (ran in 12.0s)
$ flutter test --concurrency=4
00:12 +100: All tests passed!
$ (cd example && flutter analyze)
No issues found! (ran in 5.9s)
$ (cd example && flutter test --concurrency=4)
00:19 +40: All tests passed!
$ git status --short
 M NOTICE
 M README.md
 M example/README.md
 M example/lib/gallery.dart
 M example/test/goldens/components/{account_settings,sign_in,sign_in_panel}_{light,dark}.png
 M example/test/goldens/gallery_{cream_amber,ember,teal,violet}_{light,dark}.png
 M example/test/showcase_golden_test.dart
 M lib/src/theme/forge_provider_brand.dart
 M lib/src/widgets/forge_account_settings.dart
 M lib/src/widgets/forge_sign_in_button.dart
 M lib/src/widgets/forge_sign_in_panel.dart
 M pubspec.yaml
 M test/account_settings_test.dart
 M test/no_hardcoded_colors_test.dart
 M test/sign_in_button_test.dart
 M test/sign_in_panel_test.dart
?? .claude/orchestrator/
?? assets/brand/providers/{,2.0x/,3.0x/,4.0x/}apple_{logo,mark}_{black,white}.png   (16 files)
?? tool/
```

The golden paths are brace-collapsed; git lists one per line. No lockfile changes: `example/pubspec.lock` was restored after each run, and the root `pubspec.lock` is gitignored. No `example/test/failures/` directory is left.
