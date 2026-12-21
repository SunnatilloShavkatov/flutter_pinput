# flutter_pinput

[![Pub package](https://img.shields.io/pub/v/flutter_pinput.svg)](https://pub.dev/packages/flutter_pinput)
[![GitHub stars](https://img.shields.io/github/stars/SunnatilloShavkatov/flutter_pinput.svg?style=flat&logo=github&label=stars)](https://github.com/SunnatilloShavkatov/flutter_pinput)
[![License: MIT](https://img.shields.io/badge/license-MIT-purple.svg)](LICENSE)

`Pinput` is a PIN code and one-time code (OTP) input field for Flutter: a row of boxes, one per character.

- Looks: a `PinTheme` for each pin state (default, focused, filled, following, disabled, error), animated changes,
  custom cursor, separators, `Pinput.builder` for fully custom pins.
- Input: SMS autofill on iOS and Android, clipboard paste, obscured PINs, custom on-screen keyboards.
- Forms: `validator`, `errorText`, `forceErrorState`, works inside `Form`.
- Safe defaults for codes: SMS and clipboard codes are checked before they are entered, an obscured PIN is never
  saved by state restoration, keyboard suggestions and learning are off.

> Package `flutter_pinput`, import `package:flutter_pinput/flutter_pinput.dart`, widget `Pinput`.
> It is not the `pinput` package: don't mix the two imports in one app.

## Contents

- [Install](#install)
- [Quick start](#quick-start)
- [Styling](#styling)
- [SMS autofill](#sms-autofill)
- [Controller, focus, validation](#controller-focus-validation)
- [Custom pins and keyboards](#custom-pins-and-keyboards)
- [Security checklist for OTP and PIN screens](#security-checklist-for-otp-and-pin-screens)
- [Main parameters](#main-parameters)
- [FAQ](#faq)
- [Example app](#example-app)
- [For AI agents](#for-ai-agents)

## Install

Needs Flutter `3.47` or newer (Dart `3.13`).

```sh
flutter pub add flutter_pinput material_ui
```

```dart
import 'package:flutter_pinput/flutter_pinput.dart';
import 'package:material_ui/material_ui.dart';
```

`Pinput` is built on [`material_ui`](https://pub.dev/packages/material_ui) and
[`cupertino_ui`](https://pub.dev/packages/cupertino_ui), the packages that replace `package:flutter/material.dart` and
`package:flutter/cupertino.dart`. Put it under a `MaterialApp` from `material_ui`. If some of your dependencies still
use `package:flutter/material.dart`, wrap the app with `MaterialUiCompatibilityBridge` in `MaterialApp.builder`. On an
older Flutter, stay on `flutter_pinput: 1.0.3`.

## Quick start

A 6-digit code that is checked on your server:

```dart
import 'package:flutter/services.dart';
import 'package:flutter_pinput/flutter_pinput.dart';
import 'package:material_ui/material_ui.dart';

class OtpField extends StatelessWidget {
  const OtpField({super.key, required this.onCode});

  /// Sends the code to your backend. The backend decides whether it is right.
  final ValueChanged<String> onCode;

  @override
  Widget build(BuildContext context) => Pinput(
    length: 6,
    autofocus: true,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    onCompleted: onCode,
  );
}
```

What you get without extra setup:

- a number keyboard, and the keyboard closes when all 6 digits are in;
- the iOS one-time code suggestion above the keyboard (`autofillHints` is `[AutofillHints.oneTimeCode]`);
- paste from the clipboard through the long-press menu.

## Styling

Each pin is a box described by a `PinTheme`: `width` (default 56), `height` (60), `textStyle`, `decoration`
(`BoxDecoration`), `margin`, `padding`, `constraints`.

Pass `defaultPinTheme`, then derive the other states from it, changing only what differs:

| Parameter           | Used for                                                       |
|---------------------|----------------------------------------------------------------|
| `defaultPinTheme`   | every pin that has no other theme                              |
| `focusedPinTheme`   | the pin where the next character goes                          |
| `submittedPinTheme` | pins that already have a character                             |
| `followingPinTheme` | empty pins after the focused one                               |
| `disabledPinTheme`  | all pins when `enabled: false`                                 |
| `errorPinTheme`     | all pins when there is an error (validator, `forceErrorState`) |

```dart
final defaultPinTheme = PinTheme(
  width: 56,
  height: 60,
  textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
  decoration: BoxDecoration(
    color: const Color(0xFFF2F4F7),
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: Colors.transparent),
  ),
);

Pinput(
  defaultPinTheme: defaultPinTheme,
  focusedPinTheme: defaultPinTheme.copyBorderWith(border: Border.all(color: Colors.blue, width: 2)),
  submittedPinTheme: defaultPinTheme.copyDecorationWith(color: const Color(0xFFE3ECFF)),
  errorPinTheme: defaultPinTheme.copyBorderWith(border: Border.all(color: Colors.red)),
);
```

Use the `copyWith`, `copyDecorationWith` and `copyBorderWith` helpers rather than building each theme from scratch.

More looks:

- `separatorBuilder: (index) => const SizedBox(width: 8)` puts a widget between pins;
- `showCursor`, `cursor` (any widget), `isCursorAnimationEnabled`;
- `pinAnimationType` (`scale`, `fade`, `slide`, `rotation`, `none`), `animationCurve`, `animationDuration`;
- `preFilledWidget` is shown in empty pins, for example `Text('-')`;
- `obscureText: true` with `obscuringCharacter` (default `•`) or `obscuringWidget` hides the characters.

## SMS autofill

### iOS

Nothing to set up: iOS shows the code from the SMS above the keyboard, and one tap enters it. Autofill needs a real
device, and the SMS text must mark the code in a way iOS understands (for example "Your code is 123456").

### Android

Android needs an `SmsRetriever`: a small class that waits for the SMS and returns the code. The usual way to write one
is with [`smart_auth`](https://pub.dev/packages/smart_auth), which wraps both Google APIs:

| API                                                                                            | User sees                                      | SMS must contain                                                                |
|------------------------------------------------------------------------------------------------|------------------------------------------------|---------------------------------------------------------------------------------|
| [SMS User Consent](https://developers.google.com/identity/sms-retriever/user-consent/overview) | a prompt "Allow the app to read this message?" | a 4–10 character code; nothing app-specific                                     |
| [SMS Retriever](https://developers.google.com/identity/sms-retriever/overview)                 | nothing, the code goes in by itself            | your app signature (11 characters), from `SmartAuth.instance.getAppSignature()` |

The app signature differs between debug and release signing; your backend needs the release one.

```dart
import 'package:smart_auth/smart_auth.dart';

/// SMS User Consent API. For the SMS Retriever API call getSmsWithRetrieverApi and removeSmsRetrieverApiListener.
class UserConsentSmsRetriever implements SmsRetriever {
  const UserConsentSmsRetriever(this.smartAuth);

  final SmartAuth smartAuth;

  @override
  Future<String?> getSmsCode() async {
    final result = await smartAuth.getSmsWithUserConsentApi();
    return result.data?.code;
  }

  @override
  Future<void> dispose() => smartAuth.removeUserConsentApiListener();
}
```

```dart
class _OtpScreenState extends State<OtpScreen> {
  // Create it once, not in build(). Only Android needs it.
  final SmsRetriever? _smsRetriever =
      defaultTargetPlatform == TargetPlatform.android ? UserConsentSmsRetriever(SmartAuth.instance) : null;

  @override
  Widget build(BuildContext context) => Pinput(
    smsRetriever: _smsRetriever,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    onCompleted: verifyOnServer,
  );
}
```

How `Pinput` treats your retriever:

- It enters a code only if the code has exactly `length` characters, only digits when `keyboardType` is a number
  keyboard (the default), and passes your `inputFormatters` unchanged. Anything else is dropped.
- It owns the retriever: it calls `dispose()` when it is removed or gets another retriever. Don't share one instance
  between two `Pinput`s.
- It asks for one code. For "Resend code", either pass `listenForMultipleSmsCodes: true` (it keeps listening until
  `getSmsCode()` returns `null` or throws), or pass a new retriever instance.

### With `firebase_auth`

Firebase phone auth reads the SMS for you. Put the code into the field in `verificationCompleted`:

```dart
final pinController = TextEditingController(); // a State field, disposed in dispose()

await FirebaseAuth.instance.verifyPhoneNumber(
  phoneNumber: phoneNumber,
  verificationCompleted: (credential) {
    final code = credential.smsCode;
    if (code != null) {
      pinController.setText(code);
    }
  },
  verificationFailed: (e) {},
  codeSent: (verificationId, resendToken) {},
  codeAutoRetrievalTimeout: (verificationId) {},
);
```

### Clipboard

`onClipboardFound` gets a code from the clipboard when `Pinput` appears and when the app comes back to the foreground,
for example after the user copied the code in the SMS app. It is called only while `Pinput` is enabled and empty, and
only with a code that passes the same checks as an SMS code. Fill the field yourself:

```dart
Pinput(
  controller: pinController,
  onClipboardFound: (code) => pinController.setText(code),
);
```

Leave `onClipboardFound` as `null` (the default) if the app must not read the clipboard without a tap. On iOS 16+
reading the clipboard may show the system "Allow Paste" prompt.

## Controller, focus, validation

Create controllers, focus nodes and form keys once (in `State` fields or `initState`) and dispose them in `dispose()`.

```dart
final pinController = TextEditingController();
final focusNode = FocusNode();
final formKey = GlobalKey<FormState>();

pinController.setText('123456'); // replace the whole value
pinController.append('7', 6);    // add one character, up to length 6 (custom keyboards)
pinController.delete();          // remove the last character
pinController.clear();           // empty the field

focusNode.requestFocus();        // open the keyboard
focusNode.unfocus();             // close it
```

Two ways to show an error:

```dart
// 1. The server said the code is wrong.
Pinput(
  forceErrorState: serverError != null,
  errorText: serverError,             // shown under the pins
  onChanged: (_) => clearServerError(),
);

// 2. A local rule, checked by a validator. Inside a Form, formKey.currentState!.validate() also runs it.
Pinput(
  validator: (pin) => pin != null && pin.length == 6 ? null : 'Enter all 6 digits',
  pinputAutovalidateMode: PinputAutovalidateMode.onSubmit, // validate on completion or the keyboard's done button
);
```

Change the error look with `errorTextStyle` or replace it fully with `errorBuilder: (errorText, pin) => ...`. A
validator error hides while the field is focused; set `showErrorWhenFocused: true` to keep it. `forceErrorState` is
always shown.

## Custom pins and keyboards

`Pinput.builder` hands you each pin's value, index and state, and you build the widget:

```dart
Pinput.builder(
  length: 4,
  builder: (context, pin) => AnimatedContainer(
    duration: const Duration(milliseconds: 150),
    width: 56,
    height: 56,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: switch (pin.type) {
          PinItemStateType.focused => Colors.blue,
          PinItemStateType.error => Colors.red,
          _ => Colors.grey,
        },
      ),
    ),
    child: Text(pin.value, style: const TextStyle(fontSize: 22)),
  ),
);
```

`pin.type` is one of `focused`, `submitted`, `following`, `disabled`, `error` (`initial` is deprecated and never
used).

For your own on-screen keyboard, set `useNativeKeyboard: false` and drive the field with `pinController.append(digit,
length)` and `pinController.delete()`.

## Security checklist for OTP and PIN screens

- Check the code on your server. The app only collects it.
- Never print, log or send the code to analytics, in `onChanged`, `onCompleted` or anywhere else.
- Add `inputFormatters: [FilteringTextInputFormatter.digitsOnly]` for numeric codes: `keyboardType` only picks the
  keyboard, pasted text can still contain anything (a pasted `123-456` would become `123-45`).
- Use `obscureText: true` for PINs and passcodes. Then `Pinput` ignores `restorationId`, so the PIN is never saved
  with the app's restoration data.
- Keep `enableSuggestions` and `enableIMEPersonalizedLearning` at `false` (the default), so the keyboard does not learn
  the codes.
- Set `onClipboardFound` only if reading the clipboard without a tap is acceptable for your app.
- Limit attempts and code lifetime on the server; the widget can't do that for you.

## Main parameters

| Parameter                                                        | Default                       | What it does                                            |
|------------------------------------------------------------------|-------------------------------|---------------------------------------------------------|
| `length`                                                         | `6`                           | Number of pins                                          |
| `controller`, `focusNode`                                        | internal                      | Your own controller or focus node                       |
| `onChanged`, `onCompleted`, `onSubmitted`                        | —                             | Every change, all pins filled, keyboard done button     |
| `onTap`, `onLongPress`, `onTapOutside`                           | —                             | Gestures on the field                                   |
| `smsRetriever`                                                   | `null`                        | Android SMS autofill, see [SMS autofill](#sms-autofill) |
| `listenForMultipleSmsCodes`                                      | `false`                       | Keep listening for new SMS codes                        |
| `onClipboardFound`                                               | `null`                        | Code found in the clipboard                             |
| `keyboardType`                                                   | `TextInputType.number`        | Keyboard to show                                        |
| `inputFormatters`                                                | `[]`                          | Filters for typed, pasted and autofilled text           |
| `autofillHints`                                                  | `[AutofillHints.oneTimeCode]` | Autofill type                                           |
| `obscureText`, `obscuringCharacter`, `obscuringWidget`           | `false`, `•`, —               | Hide the characters                                     |
| `enabled`, `readOnly`, `autofocus`                               | `true`, `false`, `false`      | Field state                                             |
| `closeKeyboardWhenCompleted`                                     | `true`                        | Close the keyboard when all pins are filled             |
| `useNativeKeyboard`                                              | `true`                        | `false` for a custom keyboard                           |
| `toolbarEnabled`                                                 | `true`                        | Long-press paste menu                                   |
| `hapticFeedbackType`                                             | `disabled`                    | Vibration on each input                                 |
| `validator`, `pinputAutovalidateMode`                            | —, `onSubmit`                 | Validation                                              |
| `forceErrorState`, `errorText`, `errorTextStyle`, `errorBuilder` | —                             | Error display                                           |
| `mainAxisAlignment`, `crossAxisAlignment`                        | `center`, `start`             | Layout of the row                                       |
| `restorationId`                                                  | `null`                        | State restoration, ignored when `obscureText` is `true` |

The full list with docs is on [pub.dev](https://pub.dev/documentation/flutter_pinput/latest/).

## FAQ

**iOS doesn't suggest the code.** Use a real device, not a simulator. Swap `Pinput` for a plain `TextField` with
`autofillHints: [AutofillHints.oneTimeCode]`: if that doesn't work either, the SMS text is the problem (iOS doesn't
recognize codes in every language or format).

**Android doesn't fill the code.** Check that you passed an `smsRetriever`, that the code in the SMS has exactly
`length` characters and only digits, and, for the SMS Retriever API, that the SMS ends with the app signature of the
build you are running.

**The code is entered, but onCompleted runs twice / the field fills again after a resend.** Create the controller and
the retriever once, not in `build()`. For a resend, clear the controller and pass a new retriever.

**Assertion "Pinput requires MaterialApp or Theme" or the theme is ignored.** The app uses `MaterialApp` from
`package:flutter/material.dart`. Import `package:material_ui/material_ui.dart` instead, or add
`MaterialUiCompatibilityBridge`.

## Example app

[`example/`](example) has a full phone verification screen (`lib/main.dart`) and a gallery of styles
(`lib/demo/demo.dart`). See [`example/README.md`](example/README.md) for how to run them.

## For AI agents

- [`llms.txt`](llms.txt): how to add and use `flutter_pinput` in an app (install, recipes, mistakes to avoid). It ships
  inside the package, so agents also find it in the pub cache.
- [`AGENTS.md`](AGENTS.md): how to change this repository (map, commands, rules, tests, release steps).

## Contributing

Issues and pull requests are welcome on [GitHub](https://github.com/SunnatilloShavkatov/flutter_pinput). Before a pull
request run `dart format -l 120 lib test example/lib`, `flutter analyze` and `flutter test`.

Questions about Flutter? Reach out on [LinkedIn](https://www.linkedin.com/in/sunnatillo-shavkatov-430789216/).
