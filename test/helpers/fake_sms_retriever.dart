import 'package:flutter_pinput/flutter_pinput.dart';

class FakeSmsRetriever implements SmsRetriever {
  new(this.code, {this.delay = Duration.zero, this.error});

  final String? code;
  final Duration delay;
  final Exception? error;
  int calls = 0;
  bool disposed = false;

  @override
  Future<String?> getSmsCode() async {
    calls++;
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (error case final error?) {
      throw error;
    }
    return code;
  }

  @override
  Future<void> dispose() async => disposed = true;
}
