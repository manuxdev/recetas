/// Puente UI para que la guía pida cambiar de pestaña del Shell activo.
class GuideShellBridge {
  void Function(int index)? _goToTab;

  /// Registra el callback del [ShellViewModel] vivo.
  void attach(void Function(int index) goToTab) {
    _goToTab = goToTab;
  }

  /// Quita el callback al disponer el Shell.
  void detach(void Function(int index) goToTab) {
    if (identical(_goToTab, goToTab)) {
      _goToTab = null;
    }
  }

  /// Pide ir a la pestaña [index] (0 = Inicio) si el Shell está montado.
  void requestTab(int index) => _goToTab?.call(index);
}
