Usa las skills `flutter-apply-architecture-best-practices`, `dart-add-unit-test`, `flutter-add-widget-test`, `dart-run-static-analysis` y `verification-before-completion` para refactorizar y documentar `descuidaU`:
1. Unifica `constants.dart` dentro de `AppTheme` y elimina `constants.dart`.
2. Crea el modelo tipado `lib/models/publicacion.dart` (`fromFirestore`, `toMap` y decodificación de `Blob`) y actualiza `FsService` y las pantallas.
3. Unifica el nombre de la colección `categoria` entre `FsService`, `firestore.rules` y `README.md`.
4. Reemplaza `test/widget_test.dart` por tests unitarios del modelo `Publicacion` y de `PublicacionCard` sin depender de Firebase activo.
5. Crea `.github/workflows/flutter.yml`, `LICENSE` (MIT) y actualiza `README.md` con arquitectura, decisiones técnicas e instalación.
