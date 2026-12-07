<div align="center">
  <img src="assets/images/app_logo.png" alt="Logo de descuidaU" width="220" />
  <h1>descuidaU</h1>
  <p><strong>Plataforma móvil para reportar, buscar y recuperar objetos perdidos y encontrados dentro del campus universitario.</strong></p>

  ![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
  ![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
  ![Firebase](https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-FFCA28?logo=firebase&logoColor=black)
  ![Platform](https://img.shields.io/badge/Plataforma-iOS%20%7C%20Android-2E7D32)
  ![License](https://img.shields.io/badge/Licencia-MIT-3DA639)
</div>

---

## Descripción

**descuidaU** es una aplicación móvil multiplataforma desarrollada en **Flutter** y respaldada por **Firebase**, diseñada para centralizar en tiempo real los reportes de objetos extraviados (*Perdido*) y hallados (*Encontrado*) dentro de la sede universitaria.

Este proyecto fue desarrollado como evaluación de la asignatura **Desarrollo de Aplicaciones Móviles** en la **Universidad Técnica Federico Santa María**.

---

## Funcionalidades Principales

* **Autenticación con Google:** inicio y cierre de sesión con persistencia automática de estado a través de `StreamBuilder` (`AuthWrapper`).
* **Listado en Tiempo Real:** sincronización instantánea con Cloud Firestore dividida en dos vistas mediante `NavigationBar`:
  * **Explorar:** feed general ordenado por fecha de creación descendente.
  * **Mis Publicaciones:** vista filtrada por el `uid` del usuario autenticado.
* **Publicación Validada con Fotografía:**
  * Formulario con validación completa (`GlobalKey<FormState>`) para tipo de publicación, título, categoría dinámica desde Firestore, ubicación en el campus, selector nativo de fecha y hora (`DD/MM/AAAA HH:mm`) y descripción.
  * Captura desde cámara o galería mediante `image_picker` con redimensionamiento y compresión automática (`maxWidth: 1024`, `maxHeight: 1024`) para cumplir estrictamente con el límite de **1 MB por documento** en Firestore, almacenando la imagen como binario (`Blob`).
* **Detalle y Gestión de Ciclo de Vida:**
  * Visualización completa del objeto, metadatos y autor.
  * Acciones exclusivas para el creador: marcar como **Devuelto** (actualiza estado y estilo visual) o **Eliminar** previa confirmación con `AlertDialog`.

---

## Stack Tecnológico

* **Framework:** Flutter (Material Design 3)
* **Lenguaje:** Dart
* **Autenticación:** `firebase_auth` & `google_sign_in`
* **Base de Datos NoSQL:** `cloud_firestore`
* **Multimedia y Utilidades:** `image_picker` (cámara/galería), `intl` (formateo de fechas)
* **Calidad:** `flutter_lints`, `flutter_test`, GitHub Actions

---

## Arquitectura del Proyecto

```text
descuidau/
├── assets/
│   └── images/
│       ├── app_logo.png              # Identidad visual de descuidaU
│       └── google_logo.png           # Ícono oficial para inicio de sesión
├── lib/
│   ├── main.dart                     # Inicialización de Firebase y punto de entrada
│   ├── models/
│   │   └── publicacion.dart          # Modelo tipado + fromFirestore/toMap + decodificación de Blob
│   ├── pages/
│   │   ├── detalle_page.dart         # Vista completa del objeto y acciones del autor
│   │   ├── home_page.dart            # Navegación principal (Explorar / Mis Publicaciones)
│   │   ├── login_page.dart           # Pantalla de acceso con Google
│   │   └── publicar_page.dart        # Formulario validado y compresión de imagen
│   ├── services/
│   │   ├── auth_service.dart         # Lógica de Firebase Auth y Google Sign-In
│   │   └── fs_service.dart           # Consultas Stream y operaciones CRUD en Firestore
│   ├── theme/
│   │   └── app_theme.dart            # Paleta, estilos globales y ThemeData
│   └── widgets/
│       ├── auth_wrapper.dart         # Controlador reactivo de sesión
│       └── publicacion_card.dart     # Tarjeta reutilizable con renderizado condicional
├── test/
│   ├── models/publicacion_test.dart  # Pruebas unitarias del modelo
│   └── widgets/publicacion_card_test.dart
├── firestore.rules                   # Reglas de seguridad de Cloud Firestore
├── firebase.json                     # Configuración de despliegue de las reglas
└── pubspec.yaml
```

### Decisiones técnicas

1. **Modelo tipado en lugar de `Map<String, dynamic>` sueltos.**
   `Publicacion` es la única representación de un reporte dentro de la app. Centraliza los valores por defecto, la serialización (`toMap`) y la decodificación del campo binario `foto` (que Firestore puede entregar como `Blob`, `Uint8List` o `List<int>`). Las pantallas nunca manipulan mapas crudos.

2. **Enums en vez de strings mágicos.**
   `TipoPublicacion` y `EstadoPublicacion` encapsulan los códigos persistidos (`"Perdido"`, `"Encontrado"`, `"Vigente"`, `"Devuelto"`) y toleran valores desconocidos sin lanzar excepciones.

3. **Una sola fuente de verdad para el tema.**
   Toda la paleta y los estilos viven en `AppTheme` (`lib/theme/app_theme.dart`). No existen archivos de constantes de color paralelos.

4. **Capa de servicios aislada.**
   `FsService` es el único punto que conoce nombres de colecciones y tipos de Firestore; expone `Stream<List<Publicacion>>` y `List<String>` de categorías hacia la UI. Esto permite probar la UI sin una instancia de Firebase.

5. **Orden en cliente para "Mis Publicaciones".**
   La consulta filtra por `autorUid` y ordena en memoria, evitando exigir un índice compuesto (`autorUid` + `fechaCreacion`) en Firestore.

6. **Reglas de seguridad explícitas.**
   `firestore.rules` exige sesión iniciada, restringe escritura al autor del documento y limita `update` al campo `estado`. Cualquier ruta no declarada se deniega.

---

## Modelo de Datos en Cloud Firestore

### Colección `publicaciones`
| Campo | Tipo | Descripción |
| :--- | :--- | :--- |
| `titulo` | `string` | Nombre breve del objeto perdido o encontrado |
| `descripcion` | `string` | Características detalladas y medio de contacto |
| `tipo` | `string` | `"Perdido"` o `"Encontrado"` |
| `categoria` | `string` | Categoría seleccionada desde la colección `categoria` |
| `lugar` | `string` | Sector o sala del campus donde ocurrió el evento |
| `fechaHora` | `string` | Fecha y hora formateada (`DD/MM/AAAA HH:mm`) |
| `estado` | `string` | `"Vigente"` (por defecto) o `"Devuelto"` |
| `foto` | `bytes (Blob)` | Fotografía comprimida bajo 1 MB |
| `autorNombre` | `string` | Nombre visible obtenido desde la cuenta Google |
| `autorUid` | `string` | Identificador único (`uid`) del creador en Firebase Auth |
| `fechaCreacion` | `timestamp` | Marca de tiempo del servidor (`FieldValue.serverTimestamp()`) |

### Colección `categoria`
Documentos con el campo `nombre` (`string`): `Electrónica`, `Documentos`, `Ropa y accesorios`, `Llaves`, `Útiles` y `Otros`.

El nombre de la colección es **`categoria`** (singular) y se usa de forma consistente en `FsService`, `firestore.rules` y este README.

### Reglas de seguridad

| Operación | Regla |
| :--- | :--- |
| `read` en `publicaciones` | Cualquier usuario autenticado |
| `create` en `publicaciones` | Autenticado, `autorUid == request.auth.uid`, `estado == "Vigente"`, `tipo` válido, `foto` binaria ≤ 1 MB |
| `update` en `publicaciones` | Solo el autor, sin cambiar `autorUid` y únicamente el campo `estado` |
| `delete` en `publicaciones` | Solo el autor |
| `read` en `categoria` | Cualquier usuario autenticado |
| `write` en `categoria` | Denegado (se administra desde la consola de Firebase) |

---

## Instalación y Ejecución Local

### Requisitos

* Flutter **3.47.0** (Dart **3.13+**), la versión fijada en CI
* Un proyecto de Firebase con **Authentication (proveedor Google)** y **Cloud Firestore** habilitados
* Android Studio / Xcode según la plataforma destino

### Pasos

1. **Clonar el repositorio e instalar dependencias:**
   ```bash
   git clone https://github.com/joaquinECV/descuidaU.git
   cd descuidau
   flutter pub get
   ```

2. **Configuración de Firebase** (los archivos reales no se versionan):
   * Crear un proyecto en [Firebase Console](https://console.firebase.google.com/).
   * **Android:** agregar `google-services.json` en `android/app/`.
   * **iOS:** agregar `GoogleService-Info.plist` en `ios/Runner/` y registrar el `REVERSED_CLIENT_ID` dentro de `CFBundleURLTypes` en `ios/Runner/Info.plist`.
   * Alternativa recomendada: `flutterfire configure`.

3. **Desplegar las reglas de Firestore:**
   ```bash
   firebase deploy --only firestore:rules
   ```

4. **Crear el catálogo de categorías** en la consola de Firestore: colección `categoria`, documentos con el campo `nombre`.

5. **Ejecutar la aplicación:**
   ```bash
   flutter run
   ```

---

## Calidad y Pruebas

```bash
# Formato y análisis estático
dart format lib test
flutter analyze

# Pruebas unitarias del modelo y de widgets
flutter test
```

La integración continua (`.github/workflows/flutter.yml`) fija Flutter **3.47.0** y ejecuta, en cada push y pull request hacia `main`: verificación de formato (`dart format --set-exit-if-changed`), `flutter analyze --no-fatal-infos` (los *warnings* y errores sí fallan) y `flutter test`.

Las pruebas **no requieren una instancia activa de Firebase**: el modelo se construye desde mapas y el widget recibe el modelo ya tipado.

---

## Autor

**Joaquín Eduardo Contreras Valenzuela**  
Estudiante de Informática y Desarrollo de Software — Universidad Técnica Federico Santa María (2026)

---

## Licencia

Este proyecto se distribuye bajo la licencia **MIT**. Consulta [LICENSE](LICENSE) para más detalles.
