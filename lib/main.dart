import 'package:flutter/material.dart';
import 'pantallas/pantalla_acceso_pos.dart';
import 'pantallas/pantalla_pos_venta.dart';
import 'tema/tema_app.dart';

void main() => runApp(const Material3ExpressiveApp());

class Material3ExpressiveApp extends StatelessWidget {
  const Material3ExpressiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return TemaAppScope(
      temaInicial: TemaApp.casaDelPerreo(),
      child: Builder(
        builder: (context) {
          final tema = context.tema;
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: tema.primary,
                brightness: Brightness.light,
              ),
            ),
            home: const _PantallaInicial(),
          );
        },
      ),
    );
  }
}

class _PantallaInicial extends StatelessWidget {
  const _PantallaInicial();

  @override
  Widget build(BuildContext context) {
    return PantallaAccesoPOS(
      nombreEvento: 'CASA DEL PERREO',
      alAcceder: () {
        // Navegar al POS de venta cuando el código es correcto
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const PantallaPosVenta(
              nombreEvento: 'CASA DEL PERREO',
              nombreBarra: 'VIP Zone',
            ),
          ),
        );
      },
    );
  }
}
