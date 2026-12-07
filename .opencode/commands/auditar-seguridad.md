Usa las skills `open-sourcing`, `firebase-apk-scanner` y `secure-workflow-guide` para auditar este repositorio antes de hacerlo público en mi CV:
1. Detecta llaves de Firebase, IDs personales de Apple Developer o rutas locales en todo el proyecto.
2. Saca de Git con `git rm --cached` los archivos reales de Firebase (`google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`), agrégalos al `.gitignore` y crea plantillas `.example` sanitizadas.
3. Elimina `repomix-output.xml` con `git rm -f` y agrégalo al `.gitignore`.
4. Crea `firestore.rules` validando `request.auth != null` y restringiendo `update`/`delete` a `request.auth.uid == resource.data.autorUid`.
5. Revisa `git log --stat` en modo lectura y repórtame si quedaron credenciales en commits antiguos.
