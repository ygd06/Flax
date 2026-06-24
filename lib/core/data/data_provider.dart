import 'package:flax/core/services/app_data_service.dart';
import 'package:flax/models/app_model.dart';
import 'package:flax/utils/logger.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Defines the status of the app's version compatibility.
enum VersionStatus {
  loading,
  upToDate,
  updateAvailable,
  forceUpdate,
  maintenance,
  error
}

/// A provider for app-level configuration and version status.
class DataProvider extends ChangeNotifier {
  final AppDataService _appDataService = AppDataService();

  AppData? _appData;
  AppData? get appData => _appData;

  VersionStatus _versionStatus = VersionStatus.loading;
  VersionStatus get versionStatus => _versionStatus;

  bool _isInitialized = false;

  /// Initializes the provider by checking the app's version against the server.
  Future<void> init({bool forced = false}) async {
    if (_isInitialized && !forced) return;
    _isInitialized = false;

    await _checkAppVersion();

    _isInitialized = true;
  }

  /// Checks the app's version against the configuration from Firestore.
  Future<void> _checkAppVersion() async {
    _versionStatus = VersionStatus.loading;
    notifyListeners();

    try {
      _appData = await _appDataService.getAppData();

      if (_appData == null) {
        _versionStatus = VersionStatus.error;
        return;
      }

      if (!_appData!.isAppActive) {
        _versionStatus = VersionStatus.maintenance;
        return;
      }

      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      int localVersion = int.tryParse(packageInfo.buildNumber) ?? 0;

      if (localVersion < _appData!.minRequiredVersionCode) {
        _versionStatus = VersionStatus.forceUpdate;
      } else if (localVersion < _appData!.latestVersionCode) {
        _versionStatus = VersionStatus.updateAvailable;
      } else {
        _versionStatus = VersionStatus.upToDate;
      }
    } catch (e) {
      logger.i("Version Check Failed: $e");
      _versionStatus = VersionStatus.error;
    } finally {
      notifyListeners();
    }
  }
  
  /// Clears the provider's data.
  void clear() {
    _appData = null;
    _versionStatus = VersionStatus.loading;
    _isInitialized = false;
    notifyListeners();
  }
}
