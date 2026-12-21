part of '../pinput.dart';

/// An interface for retrieving sms code. Used for SMS autofill.
/// You, as a developer should implement this interface.
///
/// [Pinput] calls [getSmsCode] once when it starts listening (again after each code when
/// [Pinput.listenForMultipleSmsCodes] is true) and calls [dispose] when it is removed from the tree or when
/// [Pinput.smsRetriever] is replaced.
///
/// For a `smart_auth` implementation see the "SMS autofill" section of the README.
abstract class SmsRetriever {
  /// This method should return the sms code.
  Future<String?> getSmsCode();

  /// Stops listening for sms and releases resources. Called by [Pinput].
  Future<void> dispose();
}
