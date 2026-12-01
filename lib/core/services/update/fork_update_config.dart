import 'update_manifest.dart';
import 'update_source.dart';

/// KelivoMeow self-hosted in-app update wiring.
///
/// Upstream Kelivo points in-app updates at the official site. The fork ships
/// only a Windows installer and a universal Android APK, both published under
/// `github.com/<repo>/releases`, together with a `release.json` asset written
/// in upstream's manifest schema.
///
/// [apply] installs fork URLs through the injectable overrides on
/// [UpdateManifest] and [UpdateSource]. When it is not called (upstream tests,
/// stock behaviour) the official defaults are used unchanged.
class ForkUpdateConfig {
  const ForkUpdateConfig();

  static const String repo = 'PasleySage/kelivo';

  static void apply() {
    UpdateManifest.releasePageOverride = (version) =>
        Uri.https('github.com', '/$repo/releases/tag/v$version');
    UpdateManifest.downloadPageOverride = Uri.https(
      'github.com',
      '/$repo/releases',
    );
    UpdateManifest.packageUrlsOverride = (manifest, platform) {
      final name = _assetName(manifest.version, manifest.build, platform);
      if (name == null) return const <Uri>[];
      // `latest/download` follows the newest fork release, so a new release is
      // the only step needed to roll out an update notice.
      return <Uri>[
        Uri.https('github.com', '/$repo/releases/latest/download/$name'),
      ];
    };
    UpdateSource.manifestOverride = Uri.https(
      'github.com',
      '/$repo/releases/latest/download/release.json',
    );
  }

  /// Asset names published by the fork release pipeline. Android ships one
  /// universal APK; macOS/Linux are not self-hosted (they fall back to the
  /// releases page).
  static String? _assetName(
    String version,
    int build,
    UpdatePlatform platform,
  ) {
    final id = '$version+$build';
    return switch (platform.target) {
      UpdateTarget.android => 'KelivoMeow_android_$id.apk',
      UpdateTarget.windowsSetup => 'KelivoMeow_windows_${id}_setup.exe',
      UpdateTarget.windowsPortable => 'KelivoMeow_windows_$id.zip',
      _ => null,
    };
  }
}
