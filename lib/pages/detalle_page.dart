import 'package:descuidau/models/publicacion.dart';
import 'package:descuidau/services/auth_service.dart';
import 'package:descuidau/services/fs_service.dart';
import 'package:descuidau/theme/app_theme.dart';
import 'package:flutter/material.dart';

class DetallePage extends StatefulWidget {
  const DetallePage({super.key, required this.publicacion});

  final Publicacion publicacion;

  @override
  State<DetallePage> createState() => _DetallePageState();
}

class _DetallePageState extends State<DetallePage> {
  late Publicacion _publicacion;
  bool _procesando = false;

  @override
  void initState() {
    super.initState();
    _publicacion = widget.publicacion;
  }

  Future<void> _marcarDevuelto() async {
    setState(() {
      _procesando = true;
    });

    try {
      await FsService().marcarComoDevuelto(_publicacion.id);
      if (!mounted) return;
      setState(() {
        _publicacion = _publicacion.copiarCon(
          estado: EstadoPublicacion.devuelto,
        );
        _procesando = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_publicacion.titulo} ha sido devuelto'),
          backgroundColor: AppTheme.secundario,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _procesando = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo actualizar el estado.'),
          backgroundColor: AppTheme.primario,
        ),
      );
    }
  }

  Future<void> _confirmarYBorrar() async {
    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar publicación'),
        content: const Text(
          '¿Estás seguro de que deseas borrar esta publicación? Se eliminará permanentemente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.perdido),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    setState(() {
      _procesando = true;
    });

    try {
      await FsService().borrarPublicacion(_publicacion.id);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Publicación eliminada correctamente.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _procesando = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al eliminar la publicación.'),
          backgroundColor: AppTheme.perdido,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Publicacion publicacion = _publicacion;
    final String? uidActual = AuthService().currentUser?.uid;
    final bool esAutor = publicacion.esAutor(uidActual);
    final bool esDevuelto = publicacion.esDevuelto;
    final bool esPerdido = publicacion.esPerdido;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del Objeto')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 340),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(18),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: publicacion.foto != null
                  ? Image.memory(publicacion.foto!, fit: BoxFit.contain)
                  : const SizedBox(
                      height: 220,
                      child: Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.white54,
                          size: 48,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: esPerdido
                      ? AppTheme.perdidoFondo
                      : AppTheme.encontradoFondo,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  publicacion.tipo.codigo.toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: esPerdido ? AppTheme.perdido : AppTheme.encontrado,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: esDevuelto
                      ? AppTheme.devueltoFondo
                      : AppTheme.vigenteFondo,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      esDevuelto ? Icons.check_circle : Icons.schedule,
                      size: 16,
                      color: esDevuelto ? AppTheme.devuelto : AppTheme.acento,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      publicacion.estado.codigo,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: esDevuelto ? AppTheme.devuelto : AppTheme.acento,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            publicacion.titulo,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 14),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(
                children: [
                  ListTile(
                    title: Text(
                      'Categoría',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    subtitle: Text(
                      publicacion.categoria,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    leading: const Icon(
                      Icons.category,
                      size: 20,
                      color: AppTheme.secundario,
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    title: Text(
                      'Lugar',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    subtitle: Text(
                      publicacion.lugar,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    leading: const Icon(
                      Icons.place_outlined,
                      size: 20,
                      color: AppTheme.secundario,
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    title: Text(
                      'Fecha y Hora',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    subtitle: Text(
                      publicacion.fechaHora,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    leading: const Icon(
                      Icons.access_time_outlined,
                      size: 20,
                      color: AppTheme.secundario,
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    title: Text(
                      'Publicado por',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    subtitle: Text(
                      publicacion.autorNombre,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    leading: const Icon(
                      Icons.person_outline,
                      size: 20,
                      color: AppTheme.secundario,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Descripción',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primario,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    publicacion.descripcion,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.45,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (esAutor) ...[
            const SizedBox(height: 24),
            if (!esDevuelto)
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: _procesando ? null : _marcarDevuelto,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.secundario,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text('Marcar como Devuelto'),
                ),
              ),
            if (!esDevuelto) const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: _procesando ? null : _confirmarYBorrar,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.perdido,
                  side: const BorderSide(color: AppTheme.perdido, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text(
                  'Eliminar Publicación',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
