import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Taxi Pay design system (navy + royal blue + taxi gold): soft blue-white canvas, white cards,
/// navy text and icons, gold for the main action and active states, blue for links and info.
/// Big rounded cards, pill buttons and a floating nav. All colours live here.
class AppTheme {
  AppTheme._();

  // Brand (taxi-pay/brand/BRAND.md) — QR poster and printed material only.
  static const yellow = Color(0xFFFFC400);
  static const navy = Color(0xFF022347);
  static const lightYellow = Color(0xFFFFF3C4);

  // App palette.
  static const accent = Color(0xFFFFC400); // taxi gold
  static const accentDeep = Color(0xFFE5A900);
  static const accentSoft = Color(0xFFFFF3C4);
  static const ink = Color(0xFF022347); // midnight blue
  static const inkSoft = Color(0xFF123454);
  static const deepNavy = Color(0xFF061B33);
  static const royal = Color(0xFF1261A0);
  static const textNavy = Color(0xFF102A43);

  /// Summary (hero) card: royal blue → midnight.
  static const heroGradient = [royal, ink];
  static const white = Color(0xFFFFFFFF);

  static const canvas = Color(0xFFF7F9FC);
  static const cardBorder = Color(0xFFE2E8F0);
  static const darkCanvas = Color(0xFF061B33);
  static const darkCard = Color(0xFF0D2742);
  static const darkBorder = Color(0xFF1D405F);

  /// Info and links (sparingly).
  static const blue = Color(0xFF1976D2);
  static const blueSoft = Color(0xFFE3EEFA);

  static const textGray = Color(0xFF64748B);
  static const inactiveIcon = Color(0xFF94A3B8);
  static const darkMuted = Color(0xFFA8B8CC);

  // Status colours — reserved for payment and operational states.
  static const success = Color(0xFF16A34A);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFDC2626);

  // Seat map colours (also used in the legend).
  static const seatAvailable = Color(0xFFDCE6F2);
  static const seatUnpaid = warning;
  static const seatPaid = success;

  /// The one fabric colour of every passenger seat on the seat map.
  static const seatFabric = Color(0xFF3E4C63);

  static const radius = 18.0;
  static const cardRadius = 20.0;

  static ThemeData light() => _theme(Brightness.light);

  static ThemeData dark() => _theme(Brightness.dark);

  static ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final surface = dark ? darkCard : white;
    final background = dark ? darkCanvas : canvas;
    final onSurface = dark ? const Color(0xFFF8FAFC) : textNavy;
    final muted = dark ? darkMuted : textGray;
    final outline = dark ? darkBorder : cardBorder;
    final field = dark ? inkSoft : white;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: ink,
      primaryContainer: dark ? const Color(0xFF3A2E00) : accentSoft,
      onPrimaryContainer: dark ? accent : ink,
      secondary: dark ? const Color(0xFF4DA3FF) : royal,
      onSecondary: white,
      secondaryContainer: dark ? inkSoft : blueSoft,
      onSecondaryContainer: onSurface,
      tertiary: success,
      onTertiary: white,
      error: error,
      onError: white,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: muted,
      surfaceContainerLowest: surface,
      surfaceContainerLow: surface,
      surfaceContainer: dark ? const Color(0xFF0F2C4A) : const Color(0xFFF2F6FA),
      surfaceContainerHigh: dark ? const Color(0xFF113150) : const Color(0xFFEEF3F8),
      surfaceContainerHighest: dark ? inkSoft : const Color(0xFFE6EDF5),
      outline: outline,
      outlineVariant: outline,
      inverseSurface: dark ? white : ink,
      onInverseSurface: dark ? ink : white,
      inversePrimary: accentDeep,
      shadow: Colors.black,
      scrim: Colors.black,
    );

    const pill = StadiumBorder();
    final base = ThemeData(brightness: brightness, useMaterial3: true).textTheme;
    TextStyle? tight(TextStyle? s, double size, FontWeight w, double spacing) =>
        s?.copyWith(fontSize: size, fontWeight: w, letterSpacing: spacing, height: 1.08, color: onSurface);
    final text = base
        .apply(bodyColor: onSurface, displayColor: onSurface)
        .copyWith(
          displaySmall: tight(base.displaySmall, 38, FontWeight.w600, -1.4),
          headlineMedium: tight(base.headlineMedium, 30, FontWeight.w600, -1.0),
          headlineSmall: tight(base.headlineSmall, 24, FontWeight.w700, -0.6),
          titleLarge: tight(base.titleLarge, 20, FontWeight.w700, -0.4),
          titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2, color: onSurface),
          titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: onSurface),
          bodyMedium: base.bodyMedium?.copyWith(color: onSurface),
          bodySmall: base.bodySmall?.copyWith(color: muted),
        );
    final buttonText = text.labelLarge?.copyWith(fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: -0.1);
    final fieldBorder = OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: BorderSide.none);

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      textTheme: text,
      scaffoldBackgroundColor: background,
      splashFactory: InkSparkle.splashFactory,
      // Every screen opens with a navy band, rounded at the bottom.
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? darkCard : ink,
        foregroundColor: white,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 4,
        toolbarHeight: 64,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(28))),
        titleTextStyle: text.titleLarge?.copyWith(
          color: white,
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        iconTheme: const IconThemeData(color: white),
        actionsIconTheme: const IconThemeData(color: white),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: ink,
              disabledBackgroundColor: dark ? darkBorder : const Color(0xFFDCE3EC),
              disabledForegroundColor: muted,
              minimumSize: const Size.fromHeight(56),
              padding: const EdgeInsets.symmetric(horizontal: 22),
              shape: pill,
              textStyle: buttonText,
              elevation: 0,
            ).copyWith(
              overlayColor: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.pressed) ? ink.withValues(alpha: 0.08) : null,
              ),
            ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: ink,
          shape: pill,
          elevation: 0,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: dark ? onSurface : ink,
          backgroundColor: surface,
          side: BorderSide(color: dark ? outline : ink, width: 2),
          shape: pill,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: onSurface,
          shape: pill,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: ink,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        extendedTextStyle: buttonText,
        shape: pill,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: field,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: fieldBorder.copyWith(borderSide: BorderSide(color: outline)),
        enabledBorder: fieldBorder.copyWith(borderSide: BorderSide(color: outline)),
        disabledBorder: fieldBorder.copyWith(borderSide: BorderSide(color: outline.withValues(alpha: 0.5))),
        focusedBorder: fieldBorder.copyWith(borderSide: BorderSide(color: dark ? accent : royal, width: 1.8)),
        errorBorder: fieldBorder.copyWith(borderSide: const BorderSide(color: error, width: 1.2)),
        focusedErrorBorder: fieldBorder.copyWith(borderSide: const BorderSide(color: error, width: 1.6)),
        labelStyle: text.bodyLarge?.copyWith(color: muted),
        floatingLabelStyle: text.bodyLarge?.copyWith(color: onSurface, fontWeight: FontWeight.w600),
        prefixIconColor: muted,
        suffixIconColor: muted,
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius), side: BorderSide(color: outline)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: accent,
        checkmarkColor: ink,
        labelStyle: text.labelLarge?.copyWith(color: onSurface, fontWeight: FontWeight.w600),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: ink, fontWeight: FontWeight.w800),
        side: BorderSide(color: outline),
        shape: pill,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: surface,
          foregroundColor: onSurface,
          selectedBackgroundColor: dark ? accent : ink,
          selectedForegroundColor: dark ? ink : accent,
          side: BorderSide(color: outline),
          shape: pill,
          minimumSize: const Size(0, 46),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? white : (dark ? inactiveIcon : white),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? success : (dark ? darkBorder : const Color(0xFFDCE3EC)),
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? (dark ? accent : ink) : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(dark ? ink : accent),
        side: BorderSide(color: muted, width: 1.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? onSurface : muted),
      ),
      // Tabs sit on the navy band: the active one a gold pill.
      tabBarTheme: TabBarThemeData(
        labelColor: ink,
        unselectedLabelColor: darkMuted,
        indicator: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(40)),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        splashBorderRadius: BorderRadius.circular(40),
        labelStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: dark ? accent : ink,
        linearTrackColor: dark ? darkBorder : const Color(0xFFDCE3EC),
        borderRadius: BorderRadius.circular(4),
      ),
      dividerTheme: DividerThemeData(color: dark ? darkBorder : const Color(0xFFEDF1F6), space: 1, thickness: 1),
      listTileTheme: ListTileThemeData(
        iconColor: onSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18),
        titleTextStyle: text.bodyLarge?.copyWith(color: onSurface, fontSize: 15, fontWeight: FontWeight.w600),
        subtitleTextStyle: text.bodySmall?.copyWith(color: muted, fontSize: 12.5),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        showDragHandle: true,
        dragHandleColor: dark ? darkBorder : const Color(0xFFCBD5E1),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: text.bodyMedium?.copyWith(color: white),
        actionTextColor: accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
    );
  }
}

/// The Taxi Pay logo with the "Scan. Pay. Ride." tagline.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 160});

  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.14),
    child: Image.asset('assets/brand/logo.png', width: size, height: size, fit: BoxFit.contain),
  );
}
