import 'dart:typed_data';

import 'package:descuidau/models/publicacion.dart';
import 'package:descuidau/theme/app_theme.dart';
import 'package:descuidau/widgets/publicacion_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// PNG 1x1 transparente válido para probar `Image.memory` sin red ni assets.
final Uint8List _pngMinimo = Uint8List.fromList(<int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, //
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, //
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41, //
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, //
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, //
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, //
  0x42, 0x60, 0x82,
]);

Publicacion _publicacion({
  String titulo = 'Audífonos negros',
  TipoPublicacion tipo = TipoPublicacion.perdido,
  EstadoPublicacion estado = EstadoPublicacion.vigente,
  String lugar = 'Laboratorio U100',
  Uint8List? foto,
}) {
  return Publicacion(
    id: 'doc-1',
    titulo: titulo,
    descripcion: 'Con estuche y cable',
    tipo: tipo,
    categoria: 'Electrónica',
    lugar: lugar,
    fechaHora: '12/05/2026 14:30',
    estado: estado,
    autorNombre: 'Joaquín Contreras',
    autorUid: 'uid-123',
    foto: foto,
  );
}

Widget _envolver(Widget hijo) {
  return MaterialApp(
    theme: AppTheme.claro,
    home: Scaffold(body: hijo),
  );
}

void main() {
  group('PublicacionCard', () {
    testWidgets('muestra título, categoría, lugar, tipo y estado', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _envolver(PublicacionCard(publicacion: _publicacion(), onTap: () {})),
      );

      expect(find.text('Audífonos negros'), findsOneWidget);
      expect(find.text('Electrónica'), findsOneWidget);
      expect(find.text('Laboratorio U100'), findsOneWidget);
      expect(find.text('PERDIDO'), findsOneWidget);
      expect(find.text('Vigente'), findsOneWidget);
    });

    testWidgets('usa el icono de reemplazo cuando no hay fotografía', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _envolver(PublicacionCard(publicacion: _publicacion(), onTap: () {})),
      );

      expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('renderiza la fotografía cuando la publicación la incluye', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _envolver(
          PublicacionCard(
            publicacion: _publicacion(foto: _pngMinimo),
            onTap: () {},
          ),
        ),
      );

      expect(find.byType(Image), findsOneWidget);
      expect(find.byIcon(Icons.image_not_supported_outlined), findsNothing);
    });

    testWidgets('omite la fila de lugar cuando está vacío', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _envolver(
          PublicacionCard(
            publicacion: _publicacion(lugar: ''),
            onTap: () {},
          ),
        ),
      );

      expect(find.byIcon(Icons.location_on_outlined), findsNothing);
    });

    testWidgets('notifica el toque en la tarjeta', (WidgetTester tester) async {
      int toques = 0;

      await tester.pumpWidget(
        _envolver(
          PublicacionCard(publicacion: _publicacion(), onTap: () => toques++),
        ),
      );

      await tester.tap(find.byType(InkWell));
      await tester.pump();

      expect(toques, 1);
    });

    testWidgets('atenúa la tarjeta y marca el estado cuando fue devuelta', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _envolver(
          PublicacionCard(
            publicacion: _publicacion(estado: EstadoPublicacion.devuelto),
            onTap: () {},
          ),
        ),
      );

      expect(find.text('Devuelto'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      final Opacity opacidad = tester.widget<Opacity>(
        find.descendant(
          of: find.byType(PublicacionCard),
          matching: find.byType(Opacity),
        ),
      );
      expect(opacidad.opacity, 0.55);
    });

    testWidgets('muestra el tipo ENCONTRADO con su propio estilo', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _envolver(
          PublicacionCard(
            publicacion: _publicacion(tipo: TipoPublicacion.encontrado),
            onTap: () {},
          ),
        ),
      );

      expect(find.text('ENCONTRADO'), findsOneWidget);

      final Text etiqueta = tester.widget<Text>(find.text('ENCONTRADO'));
      expect(etiqueta.style?.color, AppTheme.encontrado);
    });
  });
}
