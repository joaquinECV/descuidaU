import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Tipo de reporte asociado a una publicación.
enum TipoPublicacion {
  perdido('Perdido'),
  encontrado('Encontrado');

  const TipoPublicacion(this.codigo);

  /// Valor que se persiste en el campo `tipo` de Firestore.
  final String codigo;

  /// Devuelve el tipo cuyo [codigo] coincide con [valor].
  ///
  /// Un valor nulo o desconocido se interpreta como [TipoPublicacion.perdido]
  /// para no romper documentos antiguos o incompletos.
  static TipoPublicacion desdeCodigo(String? valor) {
    return TipoPublicacion.values.firstWhere(
      (TipoPublicacion tipo) => tipo.codigo == valor,
      orElse: () => TipoPublicacion.perdido,
    );
  }
}

/// Ciclo de vida de una publicación.
enum EstadoPublicacion {
  vigente('Vigente'),
  devuelto('Devuelto');

  const EstadoPublicacion(this.codigo);

  /// Valor que se persiste en el campo `estado` de Firestore.
  final String codigo;

  /// Devuelve el estado cuyo [codigo] coincide con [valor].
  ///
  /// Un valor nulo o desconocido se interpreta como
  /// [EstadoPublicacion.vigente].
  static EstadoPublicacion desdeCodigo(String? valor) {
    return EstadoPublicacion.values.firstWhere(
      (EstadoPublicacion estado) => estado.codigo == valor,
      orElse: () => EstadoPublicacion.vigente,
    );
  }
}

/// Modelo tipado de un documento de la colección `publicaciones`.
///
/// Concentra la traducción entre Firestore y la UI: la decodificación del
/// campo binario `foto` ([Blob]), los valores por defecto de documentos
/// incompletos y la serialización con [toMap].
@immutable
class Publicacion {
  const Publicacion({
    this.id = '',
    required this.titulo,
    required this.descripcion,
    required this.tipo,
    required this.categoria,
    required this.lugar,
    required this.fechaHora,
    required this.estado,
    required this.autorNombre,
    required this.autorUid,
    this.foto,
    this.fechaCreacion,
  });

  /// Construye una publicación desde un documento de Firestore.
  factory Publicacion.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> documento,
  ) {
    return Publicacion.fromMap(
      id: documento.id,
      data: documento.data() ?? const <String, dynamic>{},
    );
  }

  /// Construye una publicación desde un `Map` crudo.
  ///
  /// Se usa desde [Publicacion.fromFirestore] y desde pruebas unitarias, por
  /// lo que no requiere una instancia activa de Firebase.
  factory Publicacion.fromMap({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return Publicacion(
      id: id,
      titulo: _texto(data['titulo'], 'Sin título'),
      descripcion: _texto(data['descripcion'], ''),
      tipo: TipoPublicacion.desdeCodigo(_textoONulo(data['tipo'])),
      categoria: _texto(data['categoria'], 'Otros'),
      lugar: _texto(data['lugar'], 'No especificado'),
      fechaHora: _texto(data['fechaHora'], ''),
      estado: EstadoPublicacion.desdeCodigo(_textoONulo(data['estado'])),
      autorNombre: _texto(data['autorNombre'], 'Usuario Campus'),
      autorUid: _texto(data['autorUid'], ''),
      foto: decodificarFoto(data['foto']),
      fechaCreacion: _timestamp(data['fechaCreacion']),
    );
  }

  /// Identificador del documento. Vacío mientras no se ha persistido.
  final String id;
  final String titulo;
  final String descripcion;
  final TipoPublicacion tipo;
  final String categoria;
  final String lugar;
  final String fechaHora;
  final EstadoPublicacion estado;
  final String autorNombre;
  final String autorUid;

  /// Bytes de la fotografía (`Blob` en Firestore).
  final Uint8List? foto;

  /// Marca de tiempo del servidor. `null` antes de crear el documento.
  final Timestamp? fechaCreacion;

  bool get esPerdido => tipo == TipoPublicacion.perdido;

  bool get esDevuelto => estado == EstadoPublicacion.devuelto;

  /// Indica si [uid] es el autor de la publicación.
  bool esAutor(String? uid) => uid != null && uid.isNotEmpty && uid == autorUid;

  /// Serializa la publicación al formato almacenado en Firestore.
  ///
  /// Si [fechaCreacion] es `null` se delega al servidor con
  /// [FieldValue.serverTimestamp].
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'titulo': titulo,
      'descripcion': descripcion,
      'tipo': tipo.codigo,
      'categoria': categoria,
      'lugar': lugar,
      'fechaHora': fechaHora,
      'estado': estado.codigo,
      if (foto != null) 'foto': Blob(foto!),
      'autorNombre': autorNombre,
      'autorUid': autorUid,
      'fechaCreacion': fechaCreacion ?? FieldValue.serverTimestamp(),
    };
  }

  /// Copia la publicación cambiando solo los campos indicados.
  Publicacion copiarCon({
    String? id,
    EstadoPublicacion? estado,
    Timestamp? fechaCreacion,
  }) {
    return Publicacion(
      id: id ?? this.id,
      titulo: titulo,
      descripcion: descripcion,
      tipo: tipo,
      categoria: categoria,
      lugar: lugar,
      fechaHora: fechaHora,
      estado: estado ?? this.estado,
      autorNombre: autorNombre,
      autorUid: autorUid,
      foto: foto,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }

  /// Decodifica el campo `foto` a bytes.
  ///
  /// Soporta los tipos que Firestore puede devolver para un campo binario:
  /// [Blob], [Uint8List] y `List<int>`. Cualquier otro valor devuelve `null`.
  static Uint8List? decodificarFoto(dynamic valor) {
    if (valor == null) return null;
    if (valor is Blob) return valor.bytes;
    if (valor is Uint8List) return valor;
    if (valor is List<int>) return Uint8List.fromList(valor);
    if (valor is List) {
      try {
        return Uint8List.fromList(valor.cast<int>());
      } on TypeError {
        return null;
      }
    }
    return null;
  }

  static String _texto(dynamic valor, String porDefecto) {
    return valor is String && valor.isNotEmpty ? valor : porDefecto;
  }

  static String? _textoONulo(dynamic valor) => valor is String ? valor : null;

  static Timestamp? _timestamp(dynamic valor) {
    return valor is Timestamp ? valor : null;
  }
}
