import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'providers/app_providers.dart';
import 'routes/app_router.dart';
import 'theme/app_theme.dart';

class FluentStepsApp extends ConsumerWidget {
  const FluentStepsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final variant = ref.watch(themeVariantProvider);
    final fontScale = ref.watch(fontScaleProvider);

    final themeMode = switch (variant) {
      AppThemeVariant.system => ThemeMode.system,
      AppThemeVariant.light => ThemeMode.light,
      AppThemeVariant.dark || AppThemeVariant.highContrast => ThemeMode.dark,
    };

    final darkTheme = variant == AppThemeVariant.highContrast
        ? AppTheme.highContrast
        : AppTheme.dark;

    return MaterialApp.router(
      title: 'FluentSteps',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(fontScale),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
