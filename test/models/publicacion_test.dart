import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:descuidau/models/publicacion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const List<int> bytesFoto = <int>[1, 2, 3, 4];

  Map<String, dynamic> mapaCompleto({dynamic foto}) {
    return <String, dynamic>{
      'titulo': 'Audífonos negros',
      'descripcion': 'Con estuche y cable',
      'tipo': 'Encontrado',
      'categoria': 'Electrónica',
      'lugar': 'Laboratorio U100',
      'fechaHora': '12/05/2026 14:30',
      'estado': 'Devuelto',
      'foto': foto,
      'autorNombre': 'Joaquín Contreras',
      'autorUid': 'uid-123',
      'fechaCreacion': Timestamp.fromDate(DateTime.utc(2026, 5, 12)),
    };
  }

  group('Publicacion.fromMap', () {
    test('mapea todos los campos del documento', () {
      final Publicacion publicacion = Publicacion.fromMap(
        id: 'doc-1',
        data: mapaCompleto(foto: Blob(Uint8List.fromList(bytesFoto))),
      );

      expect(publicacion.id, 'doc-1');
      expect(publicacion.titulo, 'Audífonos negros');
      expect(publicacion.descripcion, 'Con estuche y cable');
      expect(publicacion.tipo, TipoPublicacion.encontrado);
      expect(publicacion.categoria, 'Electrónica');
      expect(publicacion.lugar, 'Laboratorio U100');
      expect(publicacion.fechaHora, '12/05/2026 14:30');
      expect(publicacion.estado, EstadoPublicacion.devuelto);
      expect(publicacion.autorNombre, 'Joaquín Contreras');
      expect(publicacion.autorUid, 'uid-123');
      expect(publicacion.foto, equals(bytesFoto));
      expect(
        publicacion.fechaCreacion,
        Timestamp.fromDate(DateTime.utc(2026, 5, 12)),
      );
    });

    test('aplica valores por defecto ante un documento incompleto', () {
      final Publicacion publicacion = Publicacion.fromMap(
        id: 'doc-2',
        data: const <String, dynamic>{},
      );

      expect(publicacion.titulo, 'Sin título');
      expect(publicacion.descripcion, isEmpty);
      expect(publicacion.tipo, TipoPublicacion.perdido);
      expect(publicacion.categoria, 'Otros');
      expect(publicacion.lugar, 'No especificado');
      expect(publicacion.estado, EstadoPublicacion.vigente);
      expect(publicacion.autorNombre, 'Usuario Campus');
      expect(publicacion.autorUid, isEmpty);
      expect(publicacion.foto, isNull);
      expect(publicacion.fechaCreacion, isNull);
    });

    test('ignora tipo y estado desconocidos sin lanzar excepciones', () {
      final Publicacion publicacion = Publicacion.fromMap(
        id: 'doc-3',
        data: const <String, dynamic>{
          'tipo': 'Prestado',
          'estado': 'Extraviado',
        },
      );

      expect(publicacion.tipo, TipoPublicacion.perdido);
      expect(publicacion.estado, EstadoPublicacion.vigente);
    });

    test('decodifica foto desde Uint8List', () {
      final Publicacion publicacion = Publicacion.fromMap(
        id: 'doc-4',
        data: mapaCompleto(foto: Uint8List.fromList(bytesFoto)),
      );

      expect(publicacion.foto, equals(bytesFoto));
    });

    test('decodifica foto desde List<int>', () {
      final Publicacion publicacion = Publicacion.fromMap(
        id: 'doc-5',
        data: mapaCompleto(foto: <int>[...bytesFoto]),
      );

      expect(publicacion.foto, equals(bytesFoto));
    });

    test('devuelve null cuando la foto tiene un tipo no soportado', () {
      final Publicacion publicacion = Publicacion.fromMap(
        id: 'doc-6',
        data: mapaCompleto(foto: 'https://ejemplo.cl/foto.png'),
      );

      expect(publicacion.foto, isNull);
    });
  });

  group('Publicacion.decodificarFoto', () {
    test('devuelve null para valores nulos', () {
      expect(Publicacion.decodificarFoto(null), isNull);
    });

    test('extrae los bytes de un Blob', () {
      final Blob blob = Blob(Uint8List.fromList(bytesFoto));

      expect(Publicacion.decodificarFoto(blob), equals(bytesFoto));
    });

    test('devuelve null para una lista con elementos no numéricos', () {
      expect(Publicacion.decodificarFoto(<dynamic>['a', 'b']), isNull);
    });
  });

  group('Publicacion.toMap', () {
    test('serializa tipo y estado con sus códigos de Firestore', () {
      final Publicacion publicacion = Publicacion.fromMap(
        id: 'doc-7',
        data: mapaCompleto(foto: Blob(Uint8List.fromList(bytesFoto))),
      );

      final Map<String, dynamic> mapa = publicacion.toMap();

      expect(mapa['tipo'], 'Encontrado');
      expect(mapa['estado'], 'Devuelto');
      expect(mapa['autorUid'], 'uid-123');
      expect(mapa['foto'], isA<Blob>());
      expect((mapa['foto'] as Blob).bytes, equals(bytesFoto));
      expect(mapa, isNot(contains('id')));
    });

    test('omite la foto cuando no existe', () {
      final Publicacion publicacion = Publicacion(
        titulo: 'Llaves',
        descripcion: 'Con llavero rojo',
        tipo: TipoPublicacion.perdido,
        categoria: 'Llaves',
        lugar: 'Casino',
        fechaHora: '01/06/2026 09:00',
        estado: EstadoPublicacion.vigente,
        autorNombre: 'Usuario Campus',
        autorUid: 'uid-9',
      );

      expect(publicacion.toMap(), isNot(contains('foto')));
    });

    test('delega la fecha de creación al servidor cuando es nula', () {
      final Publicacion publicacion = Publicacion(
        titulo: 'Mochila',
        descripcion: 'Azul con cierre roto',
        tipo: TipoPublicacion.perdido,
        categoria: 'Otros',
        lugar: 'Biblioteca',
        fechaHora: '02/06/2026 10:15',
        estado: EstadoPublicacion.vigente,
        autorNombre: 'Usuario Campus',
        autorUid: 'uid-10',
      );

      expect(publicacion.toMap()['fechaCreacion'], isA<FieldValue>());
    });

    test('permite reconstruir la publicación desde su propio mapa', () {
      final Publicacion original = Publicacion.fromMap(
        id: 'doc-8',
        data: mapaCompleto(foto: Blob(Uint8List.fromList(bytesFoto))),
      );

      final Publicacion reconstruida = Publicacion.fromMap(
        id: original.id,
        data: original.toMap(),
      );

      expect(reconstruida.titulo, original.titulo);
      expect(reconstruida.tipo, original.tipo);
      expect(reconstruida.estado, original.estado);
      expect(reconstruida.categoria, original.categoria);
      expect(reconstruida.lugar, original.lugar);
      expect(reconstruida.fechaHora, original.fechaHora);
      expect(reconstruida.autorNombre, original.autorNombre);
      expect(reconstruida.autorUid, original.autorUid);
      expect(reconstruida.foto, equals(original.foto));
      expect(reconstruida.fechaCreacion, original.fechaCreacion);
    });
  });

  group('Publicacion.esAutor', () {
    final Publicacion publicacion = Publicacion.fromMap(
      id: 'doc-9',
      data: mapaCompleto(),
    );

    test('es verdadero solo para el uid del autor', () {
      expect(publicacion.esAutor('uid-123'), isTrue);
      expect(publicacion.esAutor('uid-999'), isFalse);
    });

    test('es falso para sesiones anónimas o vacías', () {
      expect(publicacion.esAutor(null), isFalse);
      expect(publicacion.esAutor(''), isFalse);
    });
  });

  group('Publicacion.copiarCon', () {
    test('cambia el estado sin alterar el resto de los campos', () {
      final Publicacion vigente = Publicacion.fromMap(
        id: 'doc-10',
        data: mapaCompleto(foto: Blob(Uint8List.fromList(bytesFoto)))
          ..['estado'] = 'Vigente',
      );

      final Publicacion devuelta = vigente.copiarCon(
        estado: EstadoPublicacion.devuelto,
      );

      expect(devuelta.estado, EstadoPublicacion.devuelto);
      expect(devuelta.esDevuelto, isTrue);
      expect(devuelta.id, vigente.id);
      expect(devuelta.titulo, vigente.titulo);
      expect(devuelta.autorUid, vigente.autorUid);
      expect(devuelta.foto, equals(vigente.foto));
    });
  });
}
