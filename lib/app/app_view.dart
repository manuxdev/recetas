import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:recetas/app/app.router.dart';
import 'package:recetas/app/app_viewmodel.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/l10n/gen/app_localizations.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

/// Widget raíz que configura tema global, ciclo de vida, localización y enrutamiento.
class RecetasApp extends StatelessWidget {
  const RecetasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<AppViewModel>.reactive(
      viewModelBuilder: () => getIt<AppViewModel>(),
      builder: (context, viewModel, _) {
        return HookBuilder(
          builder: (context) {
            useEffect(() {
              final listener = AppLifecycleListener(
                onResume: () => unawaited(viewModel.onAppResumed()),
              );
              // Registra el scope ShowcaseView al montar la app.
              WidgetsBinding.instance.addPostFrameCallback((_) {
                getIt<GuideCoordinator>().ensureRegistered();
              });
              return listener.dispose;
            }, [viewModel]);

            // initialRoute solo al primer build: si cambia al completar
            // bienvenida durante "Ver cómo funciona", no remonta el Navigator
            // ni crea un Shell fantasma antes del kickoff de la guía.
            final initialRoute = useMemoized(
              () => viewModel.hasCompletedWelcome
                  ? Routes.shellView
                  : Routes.welcomeView,
            );

            return MaterialApp(
              debugShowCheckedModeBanner: false,
              onGenerateTitle: (ctx) => ctx.l10n.appTitle,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: viewModel.themeMode,
              locale: viewModel.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              localeResolutionCallback: viewModel.resolveLocale,
              navigatorKey: StackedService.navigatorKey,
              onGenerateRoute: StackedRouter().onGenerateRoute,
              // Evita la cadena profunda de Flutter (`/shell-view` también
              // empujaría `/` = Welcome) para que el stack raíz sea una sola ruta.
              onGenerateInitialRoutes: (routeName) {
                final route = StackedRouter().onGenerateRoute(
                  RouteSettings(name: routeName),
                );
                return [?route];
              },
              initialRoute: initialRoute,
              builder: (ctx, child) {
                final isDark = Theme.of(ctx).brightness == Brightness.dark;
                final overlay = isDark
                    ? SystemUiOverlayStyle.light.copyWith(
                        statusBarColor: Colors.transparent,
                      )
                    : SystemUiOverlayStyle.dark.copyWith(
                        statusBarColor: Colors.transparent,
                      );
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: overlay,
                  child: GuideTourLoadingHost(
                    child: child ?? const SizedBox.shrink(),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
