import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/ui/screen/batches/screens.dart';
import 'package:recetas/ui/screen/home/screens.dart';
import 'package:recetas/ui/screen/recipes/screens.dart';
import 'package:recetas/ui/screen/sales/screens.dart';
import 'package:recetas/ui/screen/shell/shell_viewmodel.dart';
import 'package:recetas/ui/screen/supplies/screens.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// Contenedor principal con barra inferior 2c ("Etiqueta colgante") y 5 pestañas.
class ShellView extends StackedView<ShellViewModel> {
  const ShellView({super.key});

  static const List<Widget> _pages = [
    HomeView(key: ValueKey('tab_home')),
    BatchesView(key: ValueKey('tab_batches')),
    SalesView(key: ValueKey('tab_sales')),
    RecipesView(key: ValueKey('tab_recipes')),
    SuppliesView(key: ValueKey('tab_supplies')),
  ];

  @override
  void onViewModelReady(ShellViewModel viewModel) {
    viewModel.init();
  }

  @override
  Widget builder(
    BuildContext context,
    ShellViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final animations = context.animations;

    final tabs = [
      NavTabItem(icon: Symbols.home_rounded, label: l10n.tabHome),
      NavTabItem(
        icon: Symbols.local_fire_department_rounded,
        label: l10n.tabBatches,
        badgeCount: viewModel.batchesBadgeCount,
      ),
      NavTabItem(icon: Symbols.sell_rounded, label: l10n.tabSales),
      NavTabItem(icon: Symbols.menu_book_rounded, label: l10n.tabRecipes),
      NavTabItem(
        icon: Symbols.inventory_2_rounded,
        label: l10n.tabSupplies,
        badgeCount: viewModel.suppliesBadgeCount,
      ),
    ];

    // IndexedStack: las pestañas siguen montadas (targets de la guía no se pierden
    // al cambiar de tab; el cambio visual sigue animado con fade).
    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: animations.screenFade,
        switchInCurve: animations.screenCurve,
        switchOutCurve: animations.exitCurve,
        child: KeyedSubtree(
          key: ValueKey<int>(viewModel.currentIndex),
          child: IndexedStack(
            index: viewModel.currentIndex,
            sizing: StackFit.expand,
            children: [
              for (var i = 0; i < _pages.length; i++)
                TickerMode(
                  enabled: i == viewModel.currentIndex,
                  child: _pages[i],
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: HangingTagNavBar(
        items: tabs,
        currentIndex: viewModel.currentIndex,
        onTap: viewModel.setIndex,
      ),
    );
  }

  @override
  ShellViewModel viewModelBuilder(BuildContext context) =>
      getIt<ShellViewModel>();
}
