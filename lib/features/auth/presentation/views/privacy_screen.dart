import 'package:material_ui/material_ui.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Política de Privacidad'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: const SafeArea(
        bottom: true, // 👈 Respeta los botones de navegación
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 48), // 👈 Más espacio abajo
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Política de Privacidad de EcoRap',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                'Última actualización: Diciembre de 2026\n\n'
                '1. Información que recopilamos\n'
                'Recopilamos tu nombre, correo electrónico, teléfono y ubicación en tiempo real para poder brindar el servicio de transporte.\n\n'
                '2. Uso de la información\n'
                'Utilizamos tus datos para: conectar pasajeros con conductores, procesar viajes, mejorar la aplicación y enviar notificaciones relacionadas con el servicio.\n\n'
                '3. Ubicación\n'
                'La ubicación se utiliza únicamente durante el uso de la aplicación para mostrar conductores cercanos y trazar rutas.\n\n'
                '4. Compartir información\n'
                'No compartimos tu información personal con terceros, excepto cuando sea necesario para el funcionamiento del servicio (por ejemplo, compartir tu ubicación con el conductor durante un viaje).\n\n'
                '5. Seguridad\n'
                'Implementamos medidas de seguridad para proteger tus datos. Sin embargo, ningún sistema es 100% seguro.\n\n'
                '6. Retención de datos\n'
                'Conservamos tu información mientras tu cuenta esté activa. Puedes solicitar la eliminación de tus datos contactándonos.\n\n'
                '7. Derechos del usuario\n'
                'Tienes derecho a acceder, corregir o eliminar tu información personal.\n\n'
                '8. Cambios en la política\n'
                'Podemos actualizar esta política ocasionalmente. Te notificaremos sobre cambios importantes.\n\n'
                '9. Contacto\n'
                'Para consultas sobre privacidad, contáctanos a privacidad@ecorap.com.',
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}