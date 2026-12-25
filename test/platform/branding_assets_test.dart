import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('platform launcher icons are configured for every target', () {
    expect(File('assets/branding/app_icon.png').existsSync(), isTrue);
    expect(File('web/favicon.png').existsSync(), isTrue);
    expect(File('web/icons/Icon-192.png').existsSync(), isTrue);
    expect(File('web/icons/Icon-512.png').existsSync(), isTrue);
    expect(
      File('web/icons/Icon-maskable-192.png').existsSync(),
      isTrue,
    );
    expect(
      File('web/icons/Icon-maskable-512.png').existsSync(),
      isTrue,
    );
    expect(
      File(
        'android/app/src/main/res/mipmap-hdpi/ic_launcher.png',
      ).existsSync(),
      isTrue,
    );
    expect(
      File(
        'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
      ).existsSync(),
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
      File(
        'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_1024.png',
      ).existsSync(),
      isTrue,
    );
    expect(File('windows/runner/resources/app_icon.ico').existsSync(), isTrue);
    expect(File('linux/icons/com.subslist.app.png').existsSync(), isTrue);
    expect(File('linux/com.subslist.app.desktop').existsSync(), isTrue);
  });

  test('native splash configuration exists for Android, iOS, and web', () {
    expect(
      File('assets/branding/splash_logo.png').existsSync(),
      isTrue,
    );
    expect(
      File('android/app/src/main/res/values-v31/styles.xml').existsSync(),
      isTrue,
    );
    expect(
      File(
        'ios/Runner/Assets.xcassets/LaunchImage.imageset/Contents.json',
      ).existsSync(),
      isTrue,
    );
    final webIndex = File('web/index.html').readAsStringSync();
    expect(webIndex, contains('splash'));
  });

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
