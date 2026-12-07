import 'dart:typed_data';

import 'package:descuidau/models/publicacion.dart';
import 'package:descuidau/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Tarjeta reutilizable que resume una [Publicacion] en el feed.
class PublicacionCard extends StatelessWidget {
  const PublicacionCard({
    super.key,
    required this.publicacion,
    required this.onTap,
  });

  final Publicacion publicacion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Uint8List? fotoBytes = publicacion.foto;
    final bool esDevuelto = publicacion.esDevuelto;
    final bool esPerdido = publicacion.esPerdido;

    final Color tipoColor = esPerdido ? AppTheme.perdido : AppTheme.encontrado;
    final Color tipoBg = esPerdido
        ? AppTheme.perdidoFondo
        : AppTheme.encontradoFondo;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      color: AppTheme.superficieTarjeta,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Opacity(
                  opacity: esDevuelto ? 0.55 : 1.0,
                  child: SizedBox(
                    width: 92,
                    height: 92,
                    child: fotoBytes != null
                        ? Image.memory(fotoBytes, fit: BoxFit.cover)
                        : Container(
                            color: Colors.grey.shade200,
                            child: const Icon(
                              Icons.image_not_supported_outlined,
                              color: Colors.grey,
                              size: 32,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: esDevuelto ? AppTheme.devueltoFondo : tipoBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            publicacion.tipo.codigo.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: esDevuelto ? AppTheme.devuelto : tipoColor,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: esDevuelto
                                ? AppTheme.devueltoFondo
                                : AppTheme.vigenteFondo,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: esDevuelto
                                  ? AppTheme.devuelto
                                  : AppTheme.acento,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                esDevuelto
                                    ? Icons.check_circle
                                    : Icons.schedule,
                                size: 12,
                                color: esDevuelto
                                    ? AppTheme.devuelto
                                    : AppTheme.acento,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                publicacion.estado.codigo,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: esDevuelto
                                      ? AppTheme.devuelto
                                      : AppTheme.acento,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      publicacion.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: esDevuelto ? AppTheme.devuelto : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.category_outlined,
                          size: 14,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            publicacion.categoria,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (publicacion.lugar.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              publicacion.lugar,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
