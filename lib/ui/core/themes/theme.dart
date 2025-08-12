import 'package:flutter/material.dart';
import 'text_styles.dart';
import 'colors.dart';

class AppTheme {
	static ThemeData light() {
		final base = ThemeData(
			colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
			useMaterial3: true,
		);

		// Use a single computed text theme (Work Sans) everywhere and apply textDark color
		final textTheme = AppTextStyles
			.workSansTextTheme(base.textTheme)
			.apply(bodyColor: AppColors.textDark, displayColor: AppColors.textDark);

		return base.copyWith(
			// Typography
			textTheme: textTheme,
			appBarTheme: base.appBarTheme.copyWith(
				titleTextStyle: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
			),

			// Color scheme wiring
			colorScheme: base.colorScheme.copyWith(
				primary: AppColors.primary,
				onPrimary: AppColors.white,
				secondary: AppColors.primary,
				onSecondary: AppColors.white,
				surface: AppColors.white,
				onSurface: AppColors.textDark,
				surfaceContainerHighest: AppColors.surfaceVariant,
				outline: AppColors.gray,
			),

			// Components
			bottomNavigationBarTheme: base.bottomNavigationBarTheme.copyWith(
				backgroundColor: AppColors.white,
				selectedItemColor: AppColors.primary,
        selectedLabelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
				unselectedItemColor: AppColors.gray,
        unselectedLabelStyle: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
			),
			inputDecorationTheme: base.inputDecorationTheme.copyWith(
				filled: true,
				fillColor: AppColors.surfaceVariant,
        labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.gray),
				contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
				constraints: const BoxConstraints(minHeight: 50),
				border: OutlineInputBorder(
					borderRadius: BorderRadius.circular(10),
					borderSide: BorderSide(color: AppColors.lightgray),
				),
				enabledBorder: OutlineInputBorder(
					borderRadius: BorderRadius.circular(10),
					borderSide: BorderSide(color: AppColors.lightgray),
				),
				focusedBorder: OutlineInputBorder(
					borderRadius: BorderRadius.circular(10),
					borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
				),
			),
			outlinedButtonTheme: OutlinedButtonThemeData(
				style: OutlinedButton.styleFrom(
					foregroundColor: AppColors.textDark,
					backgroundColor: AppColors.surfaceVariant,
					minimumSize: const Size.fromHeight(50),
					shape: RoundedRectangleBorder(
						borderRadius: BorderRadius.circular(10),
					),
					side: BorderSide(color: AppColors.lightgray),
				),
			),
			elevatedButtonTheme: ElevatedButtonThemeData(
				style: ElevatedButton.styleFrom(
					elevation: 0.0,
					backgroundColor: AppColors.primary,
					foregroundColor: AppColors.white,
					textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
					minimumSize: const Size.fromHeight(50),
					padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
					shape: RoundedRectangleBorder(
						borderRadius: BorderRadius.circular(10),
					),
				),
			),
		);
	}
}

