import 'package:fluent_ui/fluent_ui.dart';
import 'package:google_fonts/google_fonts.dart';

FluentThemeData buildFluentTheme() {
  const primary = Color(0xFF00F5A0);
  const bg = Color(0xFF0F172A);

  return FluentThemeData(
    brightness: Brightness.dark,
    accentColor: AccentColor.swatch({
      'normal': primary,
    }),
    scaffoldBackgroundColor: bg,
    fontFamily: GoogleFonts.ibmPlexMono().fontFamily,
  );
}
