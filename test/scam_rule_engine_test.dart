import 'package:flutter_test/flutter_test.dart';
import 'package:scam_sathi/models/risk_result.dart';
import 'package:scam_sathi/services/scam_rule_engine.dart';

void main() {
  const engine = ScamRuleEngine();

  List<String> ids(RiskResult r) => r.signals.map((s) => s.id).toList();

  test('empty text gives score 0 and low level', () {
    final r = engine.analyze('   ');
    expect(r.score, 0);
    expect(r.level, RiskLevel.low);
    expect(r.signals, isEmpty);
  });

  test('normal message has no signals', () {
    final r = engine.analyze('Hey, are we meeting for lunch tomorrow?');
    expect(r.score, 0);
    expect(r.level, RiskLevel.low);
  });

  test('genuine OTP SMS with "do not share" warning is not flagged', () {
    final r = engine.analyze(
      'Your OTP is 482913. Do not share it with anyone. - HDFC Bank',
    );
    expect(ids(r), isNot(contains('otp_request')));
    expect(r.level, RiskLevel.low);
  });

  test('KYC scam with short link and OTP request is high risk', () {
    final r = engine.analyze(
      'URGENT: Your SBI account will be blocked today. '
      'Update KYC immediately: http://bit.ly/sbi-kyc and share OTP.',
    );
    expect(r.level, RiskLevel.high);
    expect(r.score, 100);
    expect(
      ids(r),
      containsAll([
        'urgency',
        'kyc_update',
        'account_threat',
        'link_shortener',
        'otp_request',
      ]),
    );
  });

  test('digital arrest threat is high risk', () {
    final r = engine.analyze(
      'Your parcel contains drugs. You are under digital arrest. Do not tell anyone.',
    );
    expect(ids(r), contains('digital_arrest'));
    expect(r.level, RiskLevel.high);
  });

  test('remote access app request is high risk', () {
    final r = engine.analyze('Install AnyDesk so our executive can help you.');
    expect(ids(r), contains('remote_access_app'));
    expect(r.level, RiskLevel.high);
  });

  test('"account block" wording is flagged as an account threat', () {
    final r = engine.analyze(
      'Dear customer, your KYC is pending. Share the OTP received to avoid account block.',
    );
    expect(
      ids(r),
      containsAll(['otp_request', 'kyc_update', 'account_threat']),
    );
    expect(r.score, 80);
    expect(r.level, RiskLevel.high);
  });
}