import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:recetas/app/app_view.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _RecetasBootstrap());
}

/// Arranca L1 de inmediato en pantalla mientras se inicializa DI/SQLite en segundo plano.
class _RecetasBootstrap extends HookWidget {
  const _RecetasBootstrap();

  @override
  Widget build(BuildContext context) {
    final ready = useState(false);

    useEffect(() {
      var alive = true;
      initializeDI().then((_) {
        if (alive) {
          ready.value = true;
        }
      });
      return () {
        alive = false;
      };
    }, const []);

    return MediaQuery.fromView(
      view: View.of(context),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Theme(
          data: AppTheme.light(),
          child: AppLaunchSplash(
            isReady: ready.value,
            child: ready.value ? const RecetasApp() : const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
