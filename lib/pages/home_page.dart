import 'package:descuidau/models/publicacion.dart';
import 'package:descuidau/pages/detalle_page.dart';
import 'package:descuidau/pages/publicar_page.dart';
import 'package:descuidau/services/auth_service.dart';
import 'package:descuidau/services/fs_service.dart';
import 'package:descuidau/theme/app_theme.dart';
import 'package:descuidau/widgets/publicacion_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _paginaSeleccionada = 0;

  @override
  Widget build(BuildContext context) {
    final User? usuario = AuthService().currentUser;
    final String nombreUsuario = usuario?.displayName ?? 'Usuario';
    final String uidUsuario = usuario?.uid ?? '';

    final List<Widget> paginas = <Widget>[
      _ListarPublicaciones(
        stream: FsService().getPublicacionesStream(),
        mensajeVacio: 'Aún no hay objetos publicados en la sede.',
      ),
      _ListarPublicaciones(
        stream: FsService().getMisPublicacionesStream(uidUsuario),
        mensajeVacio: 'Todavía no has publicado ningún objeto.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'descuidaU',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              'Hola, $nombreUsuario',
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.indicador,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await AuthService().signOut();
            },
          ),
        ],
      ),
      body: IndexedStack(index: _paginaSeleccionada, children: paginas),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primario,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Publicar'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (context) => const PublicarPage()),
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _paginaSeleccionada,
        onDestinationSelected: (indice) {
          setState(() {
            _paginaSeleccionada = indice;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded, color: AppTheme.primario),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_shared_outlined),
            selectedIcon: Icon(
              Icons.folder_shared_rounded,
              color: AppTheme.primario,
            ),
            label: 'Mis Publicaciones',
          ),
        ],
      ),
    );
  }
}

class _ListarPublicaciones extends StatelessWidget {
  const _ListarPublicaciones({
    required this.stream,
    required this.mensajeVacio,
  });

  final Stream<List<Publicacion>> stream;
  final String mensajeVacio;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Publicacion>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Ocurrió un error al cargar las publicaciones.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final List<Publicacion> publicaciones =
            snapshot.data ?? const <Publicacion>[];

        if (publicaciones.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    mensajeVacio,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 88),
          itemCount: publicaciones.length,
          itemBuilder: (context, index) {
            final Publicacion publicacion = publicaciones[index];

            return PublicacionCard(
              publicacion: publicacion,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => DetallePage(publicacion: publicacion),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
