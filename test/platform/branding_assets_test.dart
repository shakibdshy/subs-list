import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/core/app_info.dart';

({int width, int height, int colorType}) _pngInfo(String path) {
  final bytes = File(path).readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  return (
    width: data.getUint32(16),
    height: data.getUint32(20),
    colorType: bytes[25],
  );
}

void main() {
  test('platform launcher icons are configured for every target', () {
    expect(File('assets/branding/app_icon.png').existsSync(), isTrue);
    expect(File('web/favicon.png').existsSync(), isTrue);
    expect(File('web/icons/Icon-192.png').existsSync(), isTrue);
    expect(File('web/icons/Icon-512.png').existsSync(), isTrue);
    expect(File('web/icons/Icon-maskable-192.png').existsSync(), isTrue);
    expect(File('web/icons/Icon-maskable-512.png').existsSync(), isTrue);
    expect(
      File('android/app/src/main/res/mipmap-hdpi/ic_launcher.png').existsSync(),
      isTrue,
    );
    expect(
      File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml')
          .existsSync(),
      isTrue,
    );
    expect(
      File(
        'ios/Runner/Assets.xcassets/AppIcon.appiconset/'
        'Icon-App-1024x1024@1x.png',
      ).existsSync(),
      isTrue,
    );
    expect(
      File('macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_1024.png')
          .existsSync(),
      isTrue,
    );
    expect(File('windows/runner/resources/app_icon.ico').existsSync(), isTrue);
    expect(File('linux/icons/com.subslist.app.png').existsSync(), isTrue);
    expect(File('linux/com.subslist.app.desktop').existsSync(), isTrue);

    final source = _pngInfo('assets/branding/app_icon.png');
    expect((source.width, source.height), (1024, 1024));
    final macSource = _pngInfo('assets/branding/app_icon_macos.png');
    expect((macSource.width, macSource.height), (1024, 1024));
    expect(macSource.colorType, 6);
    final iosIcon = _pngInfo(
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/'
      'Icon-App-1024x1024@1x.png',
    );
    expect((iosIcon.width, iosIcon.height), (1024, 1024));
    expect(iosIcon.colorType, 2);
    final placeholder = _pngInfo('web/icons/Icon-maskable-512.png');
    expect((placeholder.width, placeholder.height), (512, 512));

    final ico = File('windows/runner/resources/app_icon.ico').readAsBytesSync();
    final icoCount = ByteData.sublistView(ico).getUint16(4, Endian.little);
    expect(icoCount, greaterThanOrEqualTo(7));
    expect(AppInfo.versionLabel, '0.1.0 (1)');
  });

  test('native splash configuration exists for Android, iOS, and web', () {
    expect(File('assets/branding/splash_logo.png').existsSync(), isTrue);
    expect(
      File('android/app/src/main/res/values-v31/styles.xml').existsSync(),
      isTrue,
    );
    expect(
      File('ios/Runner/Assets.xcassets/LaunchImage.imageset/Contents.json')
          .existsSync(),
      isTrue,
    );
    final webIndex = File('web/index.html').readAsStringSync();
    expect(webIndex, contains('id="splash"'));
    expect(webIndex, contains('removeSplashFromWeb'));
    expect(webIndex, contains('flutter-first-frame'));
    expect(webIndex, isNot(contains('user-scalable=no')));
    expect(webIndex, isNot(contains('maximum-scale=1.0')));
    expect(webIndex, contains('viewport-fit=cover'));
  });

  test(
    'web deployment config has SPA fallback and Cloudflare Pages settings',
    () {
      final redirects = File('web/_redirects').readAsStringSync();
      expect(redirects, contains('/index.html'));
      expect(redirects, contains('200'));

      final wrangler = File('wrangler.toml').readAsStringSync();
      expect(wrangler, contains('pages_build_output_dir = "build/web"'));
      expect(wrangler, contains('name = "subs-list"'));
    },
  );

  test('visible application name is Subs List on every platform', () {
    expect(
      File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
      contains('android:label="Subs List"'),
    );
    expect(
      File('ios/Runner/Info.plist').readAsStringSync(),
      contains('<string>Subs List</string>'),
    );
    expect(
      File('macos/Runner/Info.plist').readAsStringSync(),
      contains('<string>Subs List</string>'),
    );
    expect(
      File('web/manifest.json').readAsStringSync(),
      contains('"name": "Subs List"'),
    );
    expect(
      File('windows/runner/main.cpp').readAsStringSync(),
      contains('L"Subs List"'),
    );
    expect(
      File('linux/runner/my_application.cc').readAsStringSync(),
      contains('gtk_window_set_title(window, "Subs List")'),
    );
  });
}
