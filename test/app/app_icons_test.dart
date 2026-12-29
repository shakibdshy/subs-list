import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/app_icons.dart';

/// Every AppIcons codepoint must resolve to a glyph in the bundled
/// Material Symbols font, so no icon silently renders as tofu.
///
/// The expected codepoints come from Google's Material Symbols list,
/// vendored at test/support/material_symbols_codepoints.txt. Reflection is
/// unavailable in Flutter tests, so the constants are listed explicitly;
/// a new icon missing from this map is caught by review, a codepoint that
//  is not in the font is caught here.
void main() {
  test('AppIcons codepoints exist in the bundled Material Symbols font', () {
    final known = <int>{
      for (final line
          in File(
            'test/support/material_symbols_codepoints.txt',
          ).readAsLinesSync())
        if (line.trim().isNotEmpty) int.parse(line.split(' ').last, radix: 16),
    };

    final icons = <String, IconData>{
      'home': AppIcons.home,
      'calendarMonth': AppIcons.calendarMonth,
      'receiptLong': AppIcons.receiptLong,
      'settings': AppIcons.settings,
      'layers': AppIcons.layers,
      'verifiedUser': AppIcons.verifiedUser,
      'darkMode': AppIcons.darkMode,
      'lightMode': AppIcons.lightMode,
      'add': AppIcons.add,
      'trendingUp': AppIcons.trendingUp,
      'search': AppIcons.search,
      'expandMore': AppIcons.expandMore,
      'expandLess': AppIcons.expandLess,
      'chevronLeft': AppIcons.chevronLeft,
      'chevronRight': AppIcons.chevronRight,
      'arrowBack': AppIcons.arrowBack,
      'arrowForward': AppIcons.arrowForward,
      'edit': AppIcons.edit,
      'delete': AppIcons.delete,
      'pause': AppIcons.pause,
      'playArrow': AppIcons.playArrow,
      'block': AppIcons.block,
      'cloud': AppIcons.cloud,
      'deployedCode': AppIcons.deployedCode,
      'autoAwesome': AppIcons.autoAwesome,
      'notifications': AppIcons.notifications,
      'notificationsActive': AppIcons.notificationsActive,
      'notificationsOff': AppIcons.notificationsOff,
      'info': AppIcons.info,
      'error': AppIcons.error,
      'errorOutline': AppIcons.errorOutline,
      'refresh': AppIcons.refresh,
      'policy': AppIcons.policy,
      'privacyTip': AppIcons.privacyTip,
      'close': AppIcons.close,
      'check': AppIcons.check,
      'calendarToday': AppIcons.calendarToday,
      'searchOff': AppIcons.searchOff,
      'dashboard': AppIcons.dashboard,
      'eventRepeat': AppIcons.eventRepeat,
      'schedule': AppIcons.schedule,
      'sync': AppIcons.sync,
      'warning': AppIcons.warning,
      'cancel': AppIcons.cancel,
      'lock': AppIcons.lock,
      'subject': AppIcons.subject,
      'category': AppIcons.category,
      'sell': AppIcons.sell,
      'repeat': AppIcons.repeat,
      'database': AppIcons.database,
      'backup': AppIcons.backup,
      'restore': AppIcons.restore,
      'deleteForever': AppIcons.deleteForever,
      'tune': AppIcons.tune,
      'swapVert': AppIcons.swapVert,
      'checkCircle': AppIcons.checkCircle,
      'radioButtonUnchecked': AppIcons.radioButtonUnchecked,
      'filterList': AppIcons.filterList,
      'sort': AppIcons.sort,
      'timer': AppIcons.timer,
      'today': AppIcons.today,
      'event': AppIcons.event,
      'eventAvailable': AppIcons.eventAvailable,
      'payments': AppIcons.payments,
      'creditCard': AppIcons.creditCard,
      'lockClock': AppIcons.lockClock,
      'autorenew': AppIcons.autorenew,
      'openInNew': AppIcons.openInNew,
      'playlistAdd': AppIcons.playlistAdd,
      'addCircle': AppIcons.addCircle,
      'shield': AppIcons.shield,
    };

    final broken = <String>[
      for (final entry in icons.entries)
        if (!known.contains(entry.value.codePoint))
          '${entry.key}: 0x${entry.value.codePoint.toRadixString(16)}',
    ];

    expect(broken, isEmpty, reason: 'Icons missing from the bundled font');
  });
}
