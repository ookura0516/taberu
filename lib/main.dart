import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'monetize/ad_service.dart';
import 'monetize/iap_service.dart';
import 'providers/profile_provider.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'theme.dart';

/// ストア用スクリーンショット・動作確認モード。
/// `--dart-define=SCREENSHOT_MODE=true` で ATT/広告などのダイアログをスキップ。
const bool kScreenshotMode = bool.fromEnvironment('SCREENSHOT_MODE');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // iOS の ATT は広告初期化より先に要求する。
  if (Platform.isIOS && !kScreenshotMode) {
    final status = await AppTrackingTransparency.trackingAuthorizationStatus;
    if (status == TrackingStatus.notDetermined) {
      await Future.delayed(const Duration(milliseconds: 200));
      await AppTrackingTransparency.requestTrackingAuthorization();
    }
  }

  await IapService.instance.initialize();
  if (!kScreenshotMode) {
    await AdService.instance.initialize();
  }

  runApp(const TaberuApp());
}

class TaberuApp extends StatelessWidget {
  const TaberuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileProvider()..load(),
      child: MaterialApp(
        title: 'TABERU?',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const _Gate(),
      ),
    );
  }
}

/// 初回は免責同意＋制限選択（オンボーディング）、以降はホームへ。
class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    if (!profile.disclaimerAccepted || !profile.hasProfile) {
      return const OnboardingScreen();
    }
    return const HomeScreen();
  }
}
