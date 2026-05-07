import 'dart:async';
import 'package:app_usage/app_usage.dart';

const Set<String> socialMediaPackages = {
  'com.instagram.android',
  'com.facebook.katana',
  'com.facebook.orca',
  'com.twitter.android',
  'com.snapchat.android',
  'com.reddit.frontpage',
  'com.google.android.youtube',
  'com.zhiliaoapp.musically',
  'com.tiktok.plugin',
  'com.zhiliao.musically',
  'com.tencent.mm',
  'com.whatsapp',
  'org.telegram.messenger',
  'com.discord',
  'com.linkedin.android',
  'com.pinterest',
};

class ScreenTimeResult {
  final double totalScreenTimeHours;
  final double socialMediaHours;

  ScreenTimeResult({
    required this.totalScreenTimeHours,
    required this.socialMediaHours,
  });
}

class ScreenTimeService {
  bool _hasUsageAccess = false;

  Future<bool> requestUsageAccess() async {
    return hasUsageAccess();
  }

  Future<bool> hasUsageAccess() async {
    if (_hasUsageAccess) return true;
    try {
      final now = DateTime.now();
      await AppUsage().getAppUsage(now.subtract(const Duration(hours: 1)), now);
      _hasUsageAccess = true;
      return true;
    } catch (e) {
      _hasUsageAccess = false;
      return false;
    }
  }

  bool get isPermissionGranted => _hasUsageAccess;

  Future<bool> checkExistingPermission() async {
    return hasUsageAccess();
  }

  Future<ScreenTimeResult> fetchScreenTime() async {
    if (!await hasUsageAccess()) {
      return ScreenTimeResult(totalScreenTimeHours: 0, socialMediaHours: 0);
    }

    try {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(hours: 24));

      final List<AppUsageInfo> usageList = await AppUsage().getAppUsage(
        yesterday,
        now,
      );

      double totalSeconds = 0;
      double socialSeconds = 0;

      for (final info in usageList) {
        final durationSeconds = info.usage.inSeconds.toDouble();
        totalSeconds += durationSeconds;

        if (socialMediaPackages.contains(info.packageName)) {
          socialSeconds += durationSeconds;
        }
      }

      return ScreenTimeResult(
        totalScreenTimeHours: totalSeconds / 3600.0,
        socialMediaHours: socialSeconds / 3600.0,
      );
    } catch (e) {
      return ScreenTimeResult(totalScreenTimeHours: 0, socialMediaHours: 0);
    }
  }
}
