# flutter_pinput example

Example app for [`flutter_pinput`](https://pub.dev/packages/flutter_pinput): a phone verification screen with a
6-digit one-time code, and a gallery of Pinput styles.

## Run

```sh
cd example
flutter pub get
flutter run                          # OTP screen (lib/main.dart)
flutter run -t lib/demo/demo.dart    # gallery of styles
```

On the OTP screen type `123456` to pass, anything else to see the error state.

## What's inside

| File                                                 | Shows                                                                                                                                                                                               |
|------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `lib/main.dart`                                      | OTP screen: pin themes per state, digits only, Android SMS autofill (SMS User Consent API via `smart_auth`), server error with `forceErrorState` + `errorText`, clearing for a retry, "Resend code" |
| `lib/demo/demo.dart`                                 | Gallery app entry point                                                                                                                                                                             |
| `lib/demo/pages/gallery_page.dart`                   | Tabs with every template below                                                                                                                                                                      |
| `lib/demo/pinput_templates/rounded_with_shadow.dart` | Rounded pins with a shadow                                                                                                                                                                          |
| `lib/demo/pinput_templates/rounded_with_cursor.dart` | Rounded pins, custom cursor, validator                                                                                                                                                              |
| `lib/demo/pinput_templates/filled.dart`              | Filled pins                                                                                                                                                                                         |
| `lib/demo/pinput_templates/filled_rounded.dart`      | Filled rounded pins                                                                                                                                                                                 |
| `lib/demo/pinput_templates/only_bottom_cursor.dart`  | Pins with a bottom line as cursor                                                                                                                                                                   |
| `lib/demo/pages/all_pinputs_page.dart`               | Every template on one page, next to a plain `TextField` for comparing autofill                                                                                                                      |
| `lib/demo/widgets/alien_keyboard.dart`               | Custom on-screen keyboard that types into a pin controller (pair it with `useNativeKeyboard: false`)                                                                                                |
| `lib/demo/builder_example.dart`                      | Fully custom pins with `Pinput.builder`                                                                                                                                                             |
| `lib/demo/sms_retriever_api_example.dart`            | Android SMS Retriever API (no user prompt, SMS must contain the app signature)                                                                                                                      |
| `lib/demo/user_consent_api_example.dart`             | Android SMS User Consent API (user taps "Allow")                                                                                                                                                    |

## SMS autofill on a device

- iOS: works on a real device; the code from the SMS appears above the keyboard. Simulators can't receive SMS.
- Android, User Consent API (`lib/main.dart`): send any SMS with a 4–10 character code to the phone; Android asks
  whether the app may read it.
- Android, SMS Retriever API: the SMS must end with your app signature
  (`SmartAuth.instance.getAppSignature()`; it differs between debug and release signing).

The example never prints the entered code. Do the same in your app: send it to your server and let the server check it.
