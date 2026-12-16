import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/premium/premium_cubit.dart';
import 'core/premium/purchase_service.dart';
import 'core/settings/app_settings_cubit.dart';
import 'core/settings/app_settings_state.dart';
import 'core/settings/app_settings_storage.dart';
import 'core/theme/app_theme.dart';
import 'features/home/mode_picker_page.dart';
import 'l10n/app_localizations.dart';

class SudoBlockApp extends StatelessWidget {
  const SudoBlockApp({super.key, this.purchaseService});

  /// Overridable for tests; defaults to the build's configured service.
  final PurchaseService? purchaseService;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AppSettingsCubit(AppSettingsStorage())..load(),
        ),
        BlocProvider(
          create: (_) =>
              PremiumCubit(purchaseService ?? defaultPurchaseService())..load(),
        ),
      ],
      child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
        builder: (context, settings) {
          return MaterialApp(
            onGenerateTitle: (context) =>
                AppLocalizations.of(context)!.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const ModePickerPage(),
          );
        },
      ),
    );
  }
}
