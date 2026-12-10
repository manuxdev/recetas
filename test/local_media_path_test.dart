import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/core/core.dart';

void main() {
  test('LocalMediaPath reubica fotos guardadas en un contenedor viejo de iOS', () {
    LocalMediaPath.configure(
      '/var/mobile/Containers/Data/Application/NEW/Documents',
    );

    expect(
      LocalMediaPath.resolve(
        '/var/mobile/Containers/Data/Application/OLD/Documents/recetas_media/photo_1.jpg',
      ),
      '/var/mobile/Containers/Data/Application/NEW/Documents/recetas_media/photo_1.jpg',
    );
    // Slugs de muestra y rutas ajenas quedan igual.
    expect(LocalMediaPath.resolve('polvorones'), 'polvorones');
    expect(LocalMediaPath.resolve('/tmp/otra.jpg'), '/tmp/otra.jpg');
    expect(LocalMediaPath.resolve(''), isNull);
    expect(LocalMediaPath.resolve(null), isNull);
  });
}
