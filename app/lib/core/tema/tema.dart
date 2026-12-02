import 'package:flutter/material.dart';

import 'olculer.dart';
import 'renkler.dart';
import 'yazi.dart';

/// Uygulamanın tek teması; renk, yazı ve ölçüler `core/tema/` dosyalarından gelir.
ThemeData uygulamaTemasi() {
  final kenar = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Olcu.dugmeKosesi),
    borderSide: BorderSide(color: Renk.alanKenari),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: Yazi.govdeAilesi,
    scaffoldBackgroundColor: Renk.zemin,
    canvasColor: Renk.zemin,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    colorScheme: ColorScheme.dark(
      primary: Renk.vurgu,
      onPrimary: Renk.vurguUstu,
      secondary: Renk.ikinci,
      onSecondary: Renk.zemin,
      error: Renk.uyari,
      onError: Renk.zemin,
      surface: Renk.yuzey,
      onSurface: Renk.yazi,
      outline: Renk.cizgi,
    ),
    textTheme: TextTheme(
      bodyLarge: Yazi.govde,
      bodyMedium: Yazi.govde,
      bodySmall: Yazi.yardimci,
      titleMedium: Yazi.bolumBasligi,
      labelLarge: Yazi.dugme,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Renk.vurgu,
      selectionColor: Renk.vurgu.withValues(alpha: 0.35),
      selectionHandleColor: Renk.vurgu,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Renk.zemin,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      hintStyle: Yazi.govde.copyWith(color: Renk.soluk.withValues(alpha: 0.7)),
      labelStyle: Yazi.govde.copyWith(color: Renk.soluk),
      floatingLabelStyle: Yazi.yardimci.copyWith(color: Renk.vurgu),
      border: kenar,
      enabledBorder: kenar,
      focusedBorder: kenar.copyWith(borderSide: BorderSide(color: Renk.vurgu, width: 1.6)),
      errorBorder: kenar.copyWith(borderSide: const BorderSide(color: Renk.uyari, width: 1.4)),
      focusedErrorBorder: kenar.copyWith(borderSide: const BorderSide(color: Renk.uyari, width: 1.8)),
      errorStyle: Yazi.yardimci.copyWith(color: Renk.uyari),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Renk.vurguUstu : Renk.soluk),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Renk.vurgu : Renk.yuzey2),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Renk.vurgu : Colors.transparent),
      checkColor: WidgetStatePropertyAll(Renk.vurguUstu),
      side: BorderSide(color: Renk.alanKenari, width: 1.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Renk.yuzey,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Olcu.kartKosesi)),
      titleTextStyle: Yazi.kartBasligi,
      contentTextStyle: Yazi.govde,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Renk.yazi,
      contentTextStyle: Yazi.govde.copyWith(color: Renk.zemin),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Olcu.dugmeKosesi)),
      width: 460,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: Renk.yazi, borderRadius: BorderRadius.circular(8)),
      textStyle: Yazi.yardimci.copyWith(color: Renk.zemin),
      waitDuration: const Duration(milliseconds: 500),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(Renk.soluk.withValues(alpha: 0.3)),
      radius: const Radius.circular(8),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: Renk.vurgu),
    dividerTheme: DividerThemeData(color: Renk.cizgi, thickness: 1, space: 1),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.windows: FadeForwardsPageTransitionsBuilder()},
    ),
  );
}
