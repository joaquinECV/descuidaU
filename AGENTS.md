# Contexto del Proyecto: descuidaU
Aplicación móvil en Flutter (Material 3) con Firebase Auth y Cloud Firestore para reportar y recuperar objetos perdidos en campus universitarios.

## Reglas de Seguridad y Git (Obligatorias)
- Nunca borres del disco local `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist` ni `lib/firebase_options.dart`. Usa solo `git rm --cached`, agrégalos al `.gitignore` y genera versiones `.example` con valores ficticios.
- Anonimiza cualquier `DEVELOPMENT_TEAM` personal en `ios/Runner.xcodeproj/project.pbxproj` dejándolo en `""`.
- Prohibido ejecutar `git push`, `git reset --hard` o reescribir el historial de Git.

## Estándares de Código y Verificación
- Usa modelos tipados en `lib/models/` en lugar de `Map<String, dynamic>` sueltos.
- Centraliza todos los colores y estilos en `AppTheme` (sin archivos `constants.dart` duplicados).
- Antes de dar por terminada cualquier tarea, ejecuta `flutter analyze` y `flutter test` hasta lograr 0 errores y 0 advertencias.
