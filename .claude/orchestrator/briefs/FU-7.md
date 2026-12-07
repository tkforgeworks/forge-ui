# Brief: FU-7 Apple sign-in button and the three-provider panel

Repo: `~/projects/forge-ui`, branch `v0.3.0/FU-7-apple-sign-in-button` (already checked out and pushed, cut from the new `v0.3.0/main`; do not switch branches).
Jira: FU-7 (read-only for you). Part of the Cheesy Scribe 1.0 Apple epic (CHEESE-73); pairs with forge-core FC-14, which is being built in parallel. forge-ui does not depend on forge-core, so nothing here waits on it.
Read `.claude/CLAUDE.md` in this repo first. Statements below about existing code come from a quick read: verify against the source and report differences.

## Ground rules

- Edit the working tree only. **Never commit, push, tag, branch, open PRs or write to Jira/GitHub.** I review the diff.
- Do not edit any `CLAUDE.md`; list needed changes in your report.
- Toolchain: `export PATH="$HOME/fvm/versions/3.47.5/bin:$PATH"` first (goldens are pinned to 3.47.5). Tests with `--concurrency=4`.
- `pub get` rewrites `pubspec.lock` / `example/pubspec.lock`: run `git checkout -- pubspec.lock example/pubspec.lock` before reporting unless you added a dependency (you should not need one).

## What exists (verify)

- `ForgeSignInProvider.apple` is reserved: `ForgeSignInButton` asserts against it and throws `UnsupportedError` in its build (`lib/src/widgets/forge_sign_in_button.dart` ~lines 65 and 89).
- `ForgeSignInPanel` already has an `onApple` callback and renders the Apple button between Google and the email form (`forge_sign_in_panel.dart` ~line 200).
- `ForgeProviderBrand` (`lib/src/theme/forge_provider_brand.dart`) holds Google's brand constants; it is the only file allowed hard-coded colours (`no_hardcoded_colors` allow list).
- `ForgeAccountSettings` offers "Link Google" through `onLink(ForgeSignInProvider)` when Google isn't linked; the provider-mark helper (~line 295–320) shows a HeroIcon placeholder for Apple.

## Goal

The panel shows Google, Apple and email in that order, at the same size and row treatment, on every platform, with no platform branching in the UI; the Apple button follows Apple's Human Interface Guidelines for Sign in with Apple.

## Requirements

1. **Apple button** in `ForgeSignInButton`, drawn to Apple's HIG: three styles (black, white, white with outline); light theme → black, dark theme → white (mirror how Google's style is chosen from the theme, and make it overridable the same way if Google's is). Apple's logo, Apple's title wording, same height and corner radius as Google's button (`ForgeProviderBrand.googleHeight` and Google's radius: Apple allows any radius and requires a minimum height of 30 pt, so matching Google satisfies both and keeps the rows identical). Title verb: use the same verb the Google button uses ("Continue with …" vs "Sign in with …") so the panel reads consistently; Apple permits "Sign in with Apple", "Sign up with Apple" and "Continue with Apple". Font: Apple specifies the system font; use the same family the Google button's row uses unless the HIG forbids it, and note the choice in the report.
2. **Brand constants** for Apple go in `ForgeProviderBrand` (colours, logo asset path, sizes). The `no_hardcoded_colors` allow list must stay unchanged apart from that file.
3. **Logo asset.** Use Apple's official logo glyph, not a redrawing. Apple serves it from `https://appleid.cdn-apple.com/appleid/button/logo?…` (and full buttons from `…/appleid/button?…`); Apple's design resources page is `https://developer.apple.com/design/resources/#sign-in-with-apple`. Fetch the logo as SVG if available (put the downloaded file in a fresh empty directory first, inspect it, then copy into `assets/`), render it with whatever the Google logo uses (check `pubspec.yaml` for `flutter_svg` or similar). If you cannot obtain the official asset, **stop and report** rather than drawing one.
4. **NOTICE:** list the Apple logo asset and Apple's terms (trademark of Apple Inc., used per Apple's guidelines for Sign in with Apple), next to the Google entry.
5. **Remove the reservation**: no assert, no `UnsupportedError`; update the doc comments that say Apple is reserved.
6. **Account settings:** the Apple mark in the linked-methods list uses the real logo; add "Link Apple" next to "Link Google" (shown when `onLink` is set and Apple isn't linked; key `linkAppleKey`), calling `onLink(ForgeSignInProvider.apple)`. Keep Google's behaviour unchanged.
7. **Showcase entry** for the Apple button in the example app, `example/README.md` updated, and **goldens in light and dark** for the button and for the three-provider panel. Update existing goldens only where the change is intended (the panel/account goldens that now include Apple); list every golden file that changed and why.
8. Widget tests: style per theme, outline variant, busy and disabled states, panel order Google → Apple → email, panel hides Apple when `onApple` is null, Link Apple shown/hidden and its callback.

## Files in scope

- `lib/src/widgets/forge_sign_in_button.dart`, `forge_sign_in_panel.dart`, `forge_account_settings.dart`
- `lib/src/theme/forge_provider_brand.dart`
- `assets/` (new Apple logo), `pubspec.yaml` (asset entry only)
- `NOTICE`, `README.md` if it lists providers
- `test/**` (new tests + goldens), `example/lib/**`, `example/README.md`

Anything else: ask first in the pane and wait.

## Done checks (repo root, PATH exported)

```
dart format --output=none --set-exit-if-changed .   # exit 0
flutter analyze                                       # "No issues found!"
flutter test --concurrency=4                          # "All tests passed!"
(cd example && flutter analyze)                       # "No issues found!"
git status --short                                    # only files in scope; no lockfiles
```

## Report

Write it to `.claude/orchestrator/reports/FU-7.md` and reply in the pane with only that path: per-file changes, the asset's source URL and format, every golden added or changed, choices you made on wording/font, any requirement you could not meet, CLAUDE.md lines to update, and the last lines of each done check.
