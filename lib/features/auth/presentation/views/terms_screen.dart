import 'package:material_ui/material_ui.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Términos y Condiciones'),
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
                'Términos y Condiciones de EcoRap',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                'Última actualización: Diciembre de 2026\n\n'
                '1. Aceptación de los términos\n'
                'Al utilizar EcoRap, aceptas estos términos y condiciones en su totalidad. Si no estás de acuerdo, no debes usar la aplicación.\n\n'
                '2. Descripción del servicio\n'
                'EcoRap es una plataforma que conecta pasajeros con conductores para servicios de transporte. No somos una empresa de transporte ni empleamos a los conductores.\n\n'
                '3. Registro y cuenta\n'
                'Debes proporcionar información veraz y actualizada. Eres responsable de mantener la confidencialidad de tu cuenta.\n\n'
                '4. Conductores\n'
                'Los conductores deben contar con licencia de conducción vigente, vehículo en buen estado y cumplir con las normas de tránsito.\n\n'
                '5. Pasajeros\n'
                'Los pasajeros deben comportarse de manera respetuosa y cumplir con las normas de convivencia.\n\n'
                '6. Tarifas y pagos\n'
                'Las tarifas son acordadas entre pasajero y conductor a través de la aplicación. EcoRap no procesa pagos directamente.\n\n'
                '7. Cancelaciones\n'
                'Ambas partes pueden cancelar un viaje antes de que inicie. Las cancelaciones frecuentes pueden afectar la calificación.\n\n'
                '8. Responsabilidad\n'
                'EcoRap no se hace responsable por daños, pérdidas o accidentes ocurridos durante el viaje. Cada usuario actúa bajo su propio riesgo.\n\n'
                '9. Modificaciones\n'
                'Nos reservamos el derecho de modificar estos términos en cualquier momento. Los cambios serán notificados en la aplicación.\n\n'
                '10. Contacto\n'
                'Para consultas sobre estos términos, contáctanos a soporte@ecorap.com.',
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}