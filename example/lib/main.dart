// flutter_pinput example: a phone verification screen with a 6-digit one-time code (OTP).
//
// What it shows:
// - Pinput styled for each pin state: default, focused, filled, error;
// - digits-only input and the keyboard closing when the code is complete;
// - SMS autofill: iOS works out of the box, Android uses `smart_auth` (SMS User Consent API);
// - checking the code on the "server", showing its error and clearing the field for a retry;
// - "Resend code", which listens for the next SMS.
//
// More looks (rounded, filled, bottom cursor, custom keyboard, Pinput.builder): `lib/demo/`, run them with
// `flutter run -t lib/demo/demo.dart`.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pinput/flutter_pinput.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_auth/smart_auth.dart';

void main() => runApp(const ExampleApp());

/// The code [verifyCodeOnServer] accepts in this example.
const String demoCode = '123456';

class ExampleApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) =>
      const MaterialApp(title: 'flutter_pinput example', debugShowCheckedModeBanner: false, home: OtpScreen());
}

class OtpScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  // Created once and disposed in dispose(). Never create them in build().
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  // Pinput owns the retriever: it disposes it when Pinput is removed or gets a new retriever.
  SmsRetriever? _smsRetriever = createSmsRetriever();

  String? _serverError;
  bool _verifying = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _verify(String code) async {
    if (_verifying) {
      return;
    }
    setState(() => _verifying = true);

    // Send the code to your backend and let it decide. Never print or log the code.
    final verified = await verifyCodeOnServer(code);
    if (!mounted) {
      return;
    }

    setState(() => _verifying = false);
    if (verified) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Phone number verified')));
      return;
    }
    // Clear first: clearing calls onChanged, which hides an old error.
    _controller.clear();
    setState(() => _serverError = 'Wrong code. Try again.');
    _focusNode.requestFocus();
  }

  void _resendCode() {
    // Ask your backend to send a new SMS here.
    _controller.clear();
    setState(() {
      _serverError = null;
      // A new retriever makes Pinput dispose the old one and wait for the next SMS.
      _smsRetriever = createSmsRetriever();
    });
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // One base look; the other states change only what differs.
    final defaultPinTheme = PinTheme(
      width: 52,
      height: 60,
      textStyle: theme.textTheme.headlineSmall,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.transparent, width: 2),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Verify your phone')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                'Enter the 6-digit code we sent you by SMS.',
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              // length defaults to 6.
              Pinput(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                smsRetriever: _smsRetriever,
                // keyboardType only picks the keyboard; this also filters pasted text.
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                defaultPinTheme: defaultPinTheme,
                focusedPinTheme: defaultPinTheme.copyBorderWith(border: Border.all(color: colors.primary, width: 2)),
                submittedPinTheme: defaultPinTheme.copyDecorationWith(color: colors.primaryContainer),
                errorPinTheme: defaultPinTheme.copyBorderWith(border: Border.all(color: colors.error, width: 2)),
                // A server error is shown with forceErrorState + errorText.
                forceErrorState: _serverError != null,
                errorText: _serverError,
                hapticFeedbackType: HapticFeedbackType.lightImpact,
                onChanged: (_) {
                  if (_serverError != null) {
                    setState(() => _serverError = null);
                  }
                },
                onCompleted: _verify,
              ),
              const SizedBox(height: 24),
              if (_verifying)
                const CircularProgressIndicator()
              else
                TextButton(onPressed: _resendCode, child: const Text("Didn't get the code? Resend")),
              const Spacer(),
              Text('Demo code: $demoCode', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// SMS autofill for Android, or null where Pinput needs no retriever (iOS, web, desktop).
///
/// iOS shows the code from the SMS above the keyboard by itself (`autofillHints` defaults to one-time code).
SmsRetriever? createSmsRetriever() =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android ? UserConsentSmsRetriever(SmartAuth.instance) : null;

/// Reads the code with the Android SMS User Consent API from `smart_auth`.
///
/// The user taps "Allow" once per SMS, and the SMS needs no app signature. To read the code without asking, use the
/// SMS Retriever API instead (`lib/demo/sms_retriever_api_example.dart`); the SMS then has to end with the app
/// signature from `SmartAuth.instance.getAppSignature()`.
class UserConsentSmsRetriever implements SmsRetriever {
  const new(this.smartAuth);

  final SmartAuth smartAuth;

  @override
  Future<String?> getSmsCode() async {
    final result = await smartAuth.getSmsWithUserConsentApi();
    return result.data?.code;
  }

  @override
  Future<void> dispose() => smartAuth.removeUserConsentApiListener();
}

/// Stands in for your backend. A real app sends the code to its server; the app never knows the right code.
Future<bool> verifyCodeOnServer(String code) async {
  await Future<void>.delayed(const Duration(milliseconds: 800));
  return code == demoCode;
}
