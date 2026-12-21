# flutter_pinput — guide for AI agents that change this repository

Agents do the coding here; a human reviews and publishes. Follow this file exactly. To *use* the package in an app,
read `llms.txt` instead.

## What this is

- Published Flutter package `flutter_pinput` (pub.dev), widget `Pinput`: PIN / OTP input with SMS autofill.
  Used for one-time codes in fintech apps, so every change is security-relevant.
- Flutter `>=3.47.0`, Dart `>=3.13.0`. Dependencies: `material_ui`, `cupertino_ui` only. Dev: `flutter_test`,
  `analysis_lints`.

## Map

- `lib/flutter_pinput.dart` — barrel, exports `src/pinput.dart` only.
- `lib/src/pinput.dart` — `Pinput` widget: both constructors, every public parameter with its doc,
  `debugFillProperties`. All other `lib/src` files are `part of` it (shared private access).
- `lib/src/pinput_state.dart` — `_PinputState`: controller/focus lifecycle, SMS retriever, clipboard, validation,
  restoration, `EditableText` setup, error rendering.
- `lib/src/models/` — `PinTheme`, `PinItemState`/`PinItemStateType`, `SmsRetriever` interface.
- `lib/src/utils/` — enums, `TextEditingController` extension (`setText`, `append`, `delete`), constants, haptics and
  clipboard mixin.
- `lib/src/widgets/` — `_PinItem` (one pin), gesture detector builder, form field, separators, cursor.
- `test/` — widget tests; `test/helpers/` (`pumpApp`, `FakeSmsRetriever`).
- `example/` — demo app; `example/lib/main.dart` is shown on pub.dev, so it must be exemplary code.
- `README.md` (humans, pub.dev page), `llms.txt` (agents using the package, published), `CHANGELOG.md`.

Never edit `LICENSE`: MIT requires every copyright line in it to stay.

Never read or edit: `build/`, `.dart_tool/`, `pubspec.lock`, `example/ios/Pods/`, generated plugin registrants,
`.idea/`.

## Commands (run from the repo root)

```sh
flutter pub get && flutter pub get --directory example
dart format lib test example/lib          # page width 120 comes from analysis_options.yaml
flutter analyze                           # must print "No issues found!" (infos fail CI too)
flutter analyze example
flutter test                              # all tests must pass
dart pub publish --dry-run                # only "modified files in git" may be warned before commit
```

CI (`.github/workflows/ci.yml`) runs format (stable only), analyze, test on Flutter `3.47.0` and `stable`, plus the
dry-run. Do not use APIs newer than Flutter 3.47.0.

## Code rules

- Match the existing style: `const new(...)` / `new(...)` constructor syntax, single quotes, trailing commas,
  `final` locals, explicit types on public API, `part` files for everything under `lib/src`.
- New public parameter: add it to BOTH constructors (`Pinput` and `Pinput.builder`, unless it is look-only), document
  it, add it to `debugFillProperties` with its real default (a test checks that), add a test.
- Public API is semver: no removed or renamed public symbol, parameter or enum value outside a major version.
  Deprecate with `@Deprecated('<what to use instead>')` first. Adding an enum value breaks users' exhaustive
  `switch` — treat it as breaking.
- Never use a deprecated member inside the package (`deprecated_member_use_from_same_package` is an error); use a
  `_` pattern in switch expressions to cover deprecated enum values.
- No new dependency without the maintainer's approval. Never bump the SDK floor without the maintainer's approval.
- Listeners added in `initState`/`didUpdateWidget` are removed in `dispose`/`didUpdateWidget`. Objects Pinput
  creates (local controller, focus node) are disposed by Pinput; caller-provided controller and focus node are not.
  The `SmsRetriever` is owned by Pinput (documented).
- No `print`. `debugPrint` only inside `if (kDebugMode)`, and never with the pin, SMS text or clipboard content.
- No `setState` after an `await` without a `mounted` check; ignore late async results from replaced objects
  (`identical(retriever, _smsRetriever)` pattern).
- Comments explain why, not what. English only.

## Security invariants (do not weaken; tests guard them)

1. Codes from outside the keyboard (SMS retriever, clipboard) go through `_acceptExternalCode`: exact `length`,
   digits only for a number keyboard, unchanged by `inputFormatters`.
2. `onClipboardFound`: clipboard is read only when the callback is set, Pinput is enabled and empty, and
   `Clipboard.hasStrings()` is true.
3. `obscureText: true` disables state restoration of the value (`restorationId` getter returns null).
4. Defaults stay privacy-safe: `enableSuggestions: false`, `enableIMEPersonalizedLearning: false`,
   `autofillHints: [AutofillHints.oneTimeCode]`.
5. The pin, SMS text and clipboard text are never logged, printed or put in exceptions.
6. Examples and docs never log the pin and never validate a real code on the client.

A change that touches one of these needs the maintainer's explicit approval and a CHANGELOG `Security:` line.

## Tests

- Every behavior change or bug fix gets a widget test in the matching file: `input_test.dart` (typing, formatters,
  keyboard, clipboard), `lifecycle_test.dart` (controller/focus/retriever swaps, restoration, dispose),
  `validation_test.dart` (validator, error state), `pinput_test.dart` (states, callbacks, SMS, builder).
- Wrap widgets with `tester.pumpApp(...)`. Mock platform calls with
  `tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, ...)` and reset it in
  `addTearDown`. The clipboard check makes two platform calls (`Clipboard.hasStrings`, then `Clipboard.getData`).
- Add negative tests for anything that accepts outside input (wrong length, non-digits, formatter changes, errors).
- Dispose controllers you create in tests (`addTearDown(controller.dispose)`).

## Workflow for a task

1. Read the relevant files from the map (use offsets for `pinput.dart` / `pinput_state.dart`).
2. Write the change and its tests.
3. Run format, `flutter analyze`, `flutter analyze example`, `flutter test`. Fix everything; never skip or delete a
   failing test to get green.
4. Update docs that the change affects: parameter doc in `pinput.dart`, `README.md`, `llms.txt`, `CHANGELOG.md`.
5. Report what changed, test results, and anything not verified. Do not commit, push, tag or publish unless asked.

## Release checklist (only when the maintainer asks for a release)

1. `pubspec.yaml` `version:` — semver: fix → patch, new parameter or behavior → minor, removal → major.
2. `CHANGELOG.md` — new `## <version>` section on top with `Security:`, `Feat:`, `Fix:`, `Deprecate:`, `Docs:`,
   `Chore:` lines.
3. Minimum Flutter/Dart in `README.md` (Install); version and minimums in the header of `llms.txt`.
4. All commands above green, including `dart pub publish --dry-run`.
5. Commit message: Conventional Commits, `<type>: <summary>` (`feat`, `fix`, `chore`, `docs`, `test`, `refactor`).
   No AI attribution lines (no `Co-Authored-By` for agents, no "Generated with …").
6. The maintainer tags `v<version>` and runs `dart pub publish`. Agents never publish.

## pub.dev and GitHub metadata

- `pubspec.yaml` `description` stays 60–180 characters and starts with "Pinput:"; keep the words PIN, OTP, SMS
  autofill. `topics`: at most 5 (`otp`, `pinput`, `pin-code`, `sms-autofill`, `passcode`).
- The GitHub repository description should match the pubspec description; topics are a superset of the pubspec
  topics. Changing them is a public action — only when the maintainer asks.
