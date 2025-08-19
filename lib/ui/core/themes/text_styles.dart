import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
	static TextTheme workSansTextTheme(TextTheme base) {
		return TextTheme(
			// Display
			displayLarge: GoogleFonts.workSans(
				textStyle: base.displayLarge,
				fontSize: 57,
				fontWeight: FontWeight.w600,
				height: 64 / 57,
				letterSpacing: -0.3,
			),
			displayMedium: GoogleFonts.workSans(
				textStyle: base.displayMedium,
				fontSize: 45,
				fontWeight: FontWeight.w600,
				height: 52 / 45,
			letterSpacing: -0.3,
			),
			displaySmall: GoogleFonts.workSans(
				textStyle: base.displaySmall,
				fontSize: 36,
				fontWeight: FontWeight.w600,
				height: 44 / 36,
			letterSpacing: -0.3,
			),

			// Headline
			headlineLarge: GoogleFonts.workSans(
				textStyle: base.headlineLarge,
				fontSize: 32,
				fontWeight: FontWeight.w600,
				height: 40 / 32,
			letterSpacing: -0.3,
			),
			headlineMedium: GoogleFonts.workSans(
				textStyle: base.headlineMedium,
				fontSize: 28,
				fontWeight: FontWeight.w600,
				height: 36 / 28,
			letterSpacing: -0.3,
			),
			headlineSmall: GoogleFonts.workSans(
				textStyle: base.headlineSmall,
				fontSize: 24,
				fontWeight: FontWeight.w600,
				height: 32 / 24,
			letterSpacing: -0.3,
			),

			// Title
			titleLarge: GoogleFonts.workSans(
				textStyle: base.titleLarge,
				fontSize: 22,
				fontWeight: FontWeight.w600,
				height: 28 / 22,
				letterSpacing: -0.3,
			),
			titleMedium: GoogleFonts.workSans(
				textStyle: base.titleMedium,
				fontSize: 16,
				fontWeight: FontWeight.w600,
				height: 24 / 16,
				letterSpacing: -0.3,
			),
			titleSmall: GoogleFonts.workSans(
				textStyle: base.titleSmall,
				fontSize: 14,
				fontWeight: FontWeight.w600,
				height: 20 / 14,
				letterSpacing: -0.3,
			),

			// Body
			bodyLarge: GoogleFonts.workSans(
				textStyle: base.bodyLarge,
				fontSize: 16,
				fontWeight: FontWeight.w400,
				height: 24 / 16,
				letterSpacing: -0.3,
			),
			bodyMedium: GoogleFonts.workSans(
				textStyle: base.bodyMedium,
				fontSize: 14,
				fontWeight: FontWeight.w400,
				height: 20 / 14,
				letterSpacing: -0.3,
			),
			bodySmall: GoogleFonts.workSans(
				textStyle: base.bodySmall,
				fontSize: 12,
				fontWeight: FontWeight.w400,
				height: 16 / 12,
				letterSpacing: -0.3,
			),

			// Label
			labelLarge: GoogleFonts.workSans(
				textStyle: base.labelLarge,
				fontSize: 14,
				fontWeight: FontWeight.w600,
				height: 20 / 14,
				letterSpacing: -0.3,
			),
			labelMedium: GoogleFonts.workSans(
				textStyle: base.labelMedium,
				fontSize: 12,
				fontWeight: FontWeight.w600,
				height: 16 / 12,
				letterSpacing: -0.3,
			),
			labelSmall: GoogleFonts.workSans(
				textStyle: base.labelSmall,
				fontSize: 11,
				fontWeight: FontWeight.w600,
				height: 16 / 11,
				letterSpacing: -0.3,
			),
		);
	}

	// Convenience getters
	static TextStyle h1(BuildContext c) => Theme.of(c).textTheme.displayLarge!;
	static TextStyle h2(BuildContext c) => Theme.of(c).textTheme.displayMedium!;
	static TextStyle h3(BuildContext c) => Theme.of(c).textTheme.displaySmall!;
	static TextStyle h4(BuildContext c) => Theme.of(c).textTheme.headlineLarge!;
	static TextStyle h5(BuildContext c) => Theme.of(c).textTheme.headlineMedium!;
	static TextStyle h6(BuildContext c) => Theme.of(c).textTheme.headlineSmall!;

	static TextStyle titleL(BuildContext c) => Theme.of(c).textTheme.titleLarge!;
	static TextStyle titleM(BuildContext c) => Theme.of(c).textTheme.titleMedium!;
	static TextStyle titleS(BuildContext c) => Theme.of(c).textTheme.titleSmall!;

	static TextStyle bodyL(BuildContext c) => Theme.of(c).textTheme.bodyLarge!;
	static TextStyle bodyM(BuildContext c) => Theme.of(c).textTheme.bodyMedium!;
	static TextStyle bodyS(BuildContext c) => Theme.of(c).textTheme.bodySmall!;

	static TextStyle labelL(BuildContext c) => Theme.of(c).textTheme.labelLarge!;
	static TextStyle labelM(BuildContext c) => Theme.of(c).textTheme.labelMedium!;
	static TextStyle labelS(BuildContext c) => Theme.of(c).textTheme.labelSmall!;
}

