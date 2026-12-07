import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:descuidau/models/publicacion.dart';

/// Acceso a Cloud Firestore para las publicaciones y sus categorías.
///
/// Es la única capa que conoce nombres de colecciones y tipos de Firestore;
/// hacia la UI siempre expone el modelo tipado [Publicacion].
class FsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Colección de reportes de objetos perdidos y encontrados.
  static const String coleccionPublicaciones = 'publicaciones';

  /// Colección de categorías disponibles para el formulario.
  ///
  /// El nombre debe coincidir con `firestore.rules` y con el README.
  static const String coleccionCategorias = 'categoria';

  CollectionReference<Map<String, dynamic>> get _publicaciones =>
      _db.collection(coleccionPublicaciones);

  /// Feed general, ordenado por fecha de creación descendente.
  Stream<List<Publicacion>> getPublicacionesStream() {
    return _publicaciones
        .orderBy('fechaCreacion', descending: true)
        .snapshots()
        .map(_aPublicaciones);
  }

  /// Publicaciones del usuario autenticado.
  ///
  /// El orden se resuelve en el cliente para no exigir un índice compuesto
  /// (`autorUid` + `fechaCreacion`) en Firestore.
  Stream<List<Publicacion>> getMisPublicacionesStream(String uid) {
    return _publicaciones.where('autorUid', isEqualTo: uid).snapshots().map((
      QuerySnapshot<Map<String, dynamic>> snapshot,
    ) {
      final List<Publicacion> publicaciones = _aPublicaciones(snapshot);
      publicaciones.sort(_masRecientePrimero);
      return publicaciones;
    });
  }

  /// Nombres de las categorías, ordenados alfabéticamente.
  Future<List<String>> getCategorias() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _db
        .collection(coleccionCategorias)
        .orderBy('nombre')
        .get();

    return snapshot.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
              doc.data()['nombre'],
        )
        .whereType<String>()
        .toList(growable: false);
  }

  /// Persiste una publicación nueva y devuelve su referencia.
  Future<DocumentReference<Map<String, dynamic>>> crearPublicacion(
    Publicacion publicacion,
  ) {
    return _publicaciones.add(publicacion.toMap());
  }

  /// Marca una publicación como devuelta.
  Future<void> marcarComoDevuelto(String id) {
    return _publicaciones.doc(id).update(<String, dynamic>{
      'estado': EstadoPublicacion.devuelto.codigo,
    });
  }

  /// Elimina definitivamente una publicación.
  Future<void> borrarPublicacion(String id) {
    return _publicaciones.doc(id).delete();
  }

  static List<Publicacion> _aPublicaciones(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs.map(Publicacion.fromFirestore).toList(growable: false);
  }

  static int _masRecientePrimero(Publicacion a, Publicacion b) {
    final Timestamp? fechaA = a.fechaCreacion;
    final Timestamp? fechaB = b.fechaCreacion;
    if (fechaA == null && fechaB == null) return 0;
    if (fechaA == null) return 1;
    if (fechaB == null) return -1;
    return fechaB.compareTo(fechaA);
  }
}
