import 'package:flutter/cupertino.dart';

/// Settings subtree page factory: Cupertino horizontal transitions (R27).
Page<void> settingsCupertinoPageFactory({
  required LocalKey key,
  required Widget child,
}) {
  return CupertinoPage<void>(key: key, child: child);
}
