import 'dart:io';
import 'package:ookura_boot/ookura_boot.dart';
import 'gen/ookura_boot_config.g.dart';
import 'ookura/boot.dart';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ookura_compat/ookura_compat.dart';

import 'monetize/ad_service.dart';
import 'monetize/iap_service.dart';
import 'providers/profile_provider.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'theme.dart';

/// ストア用スクリーンショット・動作確認モード。
/// `--dart-define=SCREENSHOT_MODE=true` で ATT/広告などのダイアログをスキップ。
const bool kScreenshotMode = bool.fromEnvironment('SCREENSHOT_MODE');

void main() {
  // 安全起動。runApp が最初に走り、初期化は下の BootTask で追いかける。
  // 例外は runZonedGuarded / PlatformDispatcher.onError / ErrorWidget.builder
  // の3経路で拾われ、白画面にはならない。
  ookuraGuardedMain(
    config: kOokuraBootConfig,
    appBuilder: (boot) => const TaberuApp(),
    tasks: () => [
      // 旧 main() の初期化。タイムアウト付きで、失敗しても起動は続く。
      BootTask('legacy-init', () async {
          await bootOokura();

          try { await OokuraCore.instance.init(appId: 'taberu'); } catch (_) {}

          // iOS の ATT は広告初期化より先に要求する。
          if (Platform.isIOS && !kScreenshotMode) {
            try {
              final status = await AppTrackingTransparency.trackingAuthorizationStatus
                  .timeout(const Duration(seconds: 4));
              if (status == TrackingStatus.notDetermined) {
                await Future.delayed(const Duration(milliseconds: 200));
                await AppTrackingTransparency.requestTrackingAuthorization()
                    .timeout(const Duration(seconds: 4));
              }
            } catch (e) {
              // ignore init failure; ensure app still launches
            }
          }

          try {
            await IapService.instance.initialize().timeout(const Duration(seconds: 4));
          } catch (e) {
            // ignore init failure; ensure app still launches
          }
          if (!kScreenshotMode) {
            try {
              await AdService.instance.initialize().timeout(const Duration(seconds: 4));
            } catch (e) {
              // ignore init failure; ensure app still launches
            }
          }
      }, timeout: const Duration(seconds: 12)),
    ],
  );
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
