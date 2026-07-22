import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:toastification/toastification.dart';
import 'l10n/app_localizations.dart';
import 'pages/splash_page.dart';
import 'themes.dart';

void main() {
  runApp(
    const ToastificationWrapper(
      child: MoeentechApp(),
    ),
  );
}

class MoeentechApp extends StatelessWidget {
  const MoeentechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.locale,
      builder: (context, locale, _) {
        return ValueListenableBuilder<ThemeMode>(
          valueListenable: AppTheme.themeMode,
          builder: (context, mode, _) {
            return MaterialApp(
              title: S.current.appName,
              debugShowCheckedModeBanner: false,
              locale: locale,
              supportedLocales: const [Locale('en'), Locale('ar')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              themeMode: mode,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              builder: (context, child) {
                return Directionality(
                  textDirection: locale.languageCode == 'ar'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: child!,
                );
              },
              home: const SplashPage(),
            );
          },
        );
      },
    );
  }
}
