## 2.1.1

* Chore: Publish `analysis_options.yaml` so pub.dev formats with the package page width (120); restores the full
  static analysis score.

## 2.1.0

* Security: SMS and clipboard codes are entered only when they have `length` characters, only digits for a number
  `keyboardType` and pass `inputFormatters` unchanged.
* Security: `onClipboardFound` reads the clipboard only while Pinput is enabled and empty and the clipboard has text.
* Security: an obscured pin (`obscureText: true`) is no longer written to state restoration.
* Security: `enableSuggestions` defaults to `false`; SMS retriever errors are printed only in debug builds.
* Feat: `listenForMultipleSmsCodes` keeps listening for resent SMS codes.
* Fix: `onChanged` after switching between two external controllers; `FormField` value follows controller changes.
* Deprecate: `AndroidSmsAutofillMethod` and `PinItemStateType.initial` (both unused by Pinput).
* Docs: `llms.txt` (guide for AI agents that use the package) and `AGENTS.md` (guide for agents that maintain it);
  examples no longer print the entered pin.
* Docs: Rewrote the README (quick start, styling, SMS autofill, security checklist, parameter table, FAQ).
* Docs: Rewrote the example app as a phone verification screen (SMS autofill, server check, resend) and added
  `example/README.md`; removed the unused `example/lib/test_examples.dart`.

## 2.0.4

* Chore: Bump `material_ui` to `^1.10.0` and `cupertino_ui` to `^1.1.6`.

## 2.0.3

* Chore: Bump `material_ui` to `^1.7.0` and `cupertino_ui` to `^1.1.3`.

## 2.0.2

* Chore: Bump `material_ui` to `^1.6.0` and `cupertino_ui` to `^1.1.2`.

## 2.0.1

* Fix: `Pinput.builder` now defaults `autofillHints` to `[AutofillHints.oneTimeCode]`, matching `Pinput()`,
  so iOS SMS code autofill works out of the box with the builder constructor too.
* Fix: Characters made of several UTF-16 code units (emoji, combined characters) now fill exactly one pin
  instead of being split across pins. `PinputControllerExt.length`, `delete()` and `append()` count characters too.
* Fix: Replacing `smsRetriever` now disposes the old retriever and listens to the new one; a late code from
  the replaced retriever is ignored.
* Fix: The animated cursor no longer keeps scheduling frames, so `WidgetTester.pumpAndSettle` settles while
  `Pinput` is focused. The cursor now blinks like the native caret instead of pulsing continuously.
* Fix: Decreasing `length` now trims a longer pin to the new length instead of keeping the extra characters.
* Fix: `debugFillProperties` no longer lists `enabled`, `obscureText` and `keyboardType` twice, and reports the
  real defaults of `useNativeKeyboard`, `textInputAction`, `separatorBuilder` and `autofillHints`.
* Docs: README explains how to accept digits only with `FilteringTextInputFormatter.digitsOnly`.
* Docs: Updated the `SmsRetriever` documentation and SmartAuth example to `smart_auth` 3.x.
* Chore: Removed the legacy `_ambiguate` helper and a no-op platform `switch`.
* Chore: Added GitHub Actions CI (format, analyze, test, publish dry-run on Flutter 3.47.0 and stable)
  and tests for validation, input, keyboard, clipboard, SMS retriever and widget lifecycle.
* Chore: Rewrote the 1.0.0 and 1.0.1 changelog entries from the git history.

## 2.0.0

* **Breaking:** Migrated from `package:flutter/material.dart` and `package:flutter/cupertino.dart` to the decoupled
  [`material_ui`](https://pub.dev/packages/material_ui) and [`cupertino_ui`](https://pub.dev/packages/cupertino_ui) packages.
  `Pinput` must now be used under a `MaterialApp` / `Theme` from `material_ui`; see the migration guide in the README.
* **Breaking:** Minimum SDK raised to Dart `3.13` / Flutter `3.47`. Stay on `1.0.3` for older Flutter versions.
* Breaking: Removed `hintLocales` parameter.
* Perf: Dropped `IntrinsicWidth` (extra layout pass); layout is unchanged, verified across parent constraints.
* Fix: Resolved pub.dev static analysis warnings (`document_ignores`, `unnecessary_unawaited`).
* Chore: Published package now ships only `example/lib/main.dart` (archive 26 KB -> 21 KB).
* Chore: Constructors use the new `new` syntax.

## 1.0.3

* Refactor: Code cleanup and optimization in pinput.dart and pinput_state.dart.
* Update: Improve code structure and maintainability.
* Update: Example app improvements and updates.

## 1.0.2

* Fix: Correct issue tracker URL in pubspec.yaml (changed from `.gitissues` to `/issues`).
* Update: Update README.md with correct pub package link (changed from `pinput` to `flutter_pinput`).
* Update: GitHub repository links in README.md point to `SunnatilloShavkatov/flutter_pinput`.
* Update: Update LinkedIn profile link in README.md.

## 1.0.1

* Chore: Point `homepage`, `repository` and `issue_tracker` to this repository.
* Chore: Removed files this repository does not use (funding, issue templates, migration guide, publish script).

## 1.0.0

* Initial release of `flutter_pinput`.
* Breaking: Removed `SmsRetriever.listenForMultipleSms`.
