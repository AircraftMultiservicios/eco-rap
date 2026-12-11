import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/network/dio_client.dart';

class RatingSheet extends StatefulWidget {
  final String rideId;
  final String role; // 'passenger' o 'driver'

  const RatingSheet({
    super.key,
    required this.rideId,
    required this.role,
  });

  @override
  State<RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<RatingSheet> {
  int _selectedRating = 0;
  bool _isLoading = false;
  final Dio _dio = DioClient.instance.dio;

  Future<void> _submitRating() async {
    if (_selectedRating == 0) return;

    setState(() => _isLoading = true);

    try {
      await _dio.post(
        '/rides/${widget.rideId}/rate',
        data: {'rating': _selectedRating},
      );

      if (!mounted) return;
      Navigator.pop(context); // Cerramos el panel tras calificar
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Gracias por calificar!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al enviar la calificación'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, 
              height: 4, 
              decoration: BoxDecoration(
                color: Colors.grey[600], 
                borderRadius: BorderRadius.circular(2)
              )
            ),
            const SizedBox(height: 20),
            Text(
              widget.role == 'passenger' ? 'Califica a tu conductor' : 'Califica a tu pasajero',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 24),
            
            // Estrellitas
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  iconSize: 48,
                  icon: Icon(
                    index < _selectedRating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                  ),
                  onPressed: () {
                    setState(() {
                      _selectedRating = index + 1;
                    });
                  },
                );
              }),
            ),
            
            const SizedBox(height: 32),
            
            ElevatedButton(
              onPressed: _selectedRating == 0 || _isLoading ? null : _submitRating,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: _isLoading 
                  ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Enviar Calificación', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}