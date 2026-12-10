import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart'; // 👈 Cambia esta línea
import 'package:go_router/go_router.dart'; // 👈 Importante
import 'package:latlong2/latlong.dart';

class SearchDestinationScreen extends StatefulWidget {
  const SearchDestinationScreen({super.key});

  @override
  State<SearchDestinationScreen> createState() => _SearchDestinationScreenState();
}

class _SearchDestinationScreenState extends State<SearchDestinationScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Dio _dio = Dio();
  
  List<dynamic> _searchResults = [];
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _searchAddress() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _searchResults = [];
    });

    try {
      final response = await _dio.get(
        'https://nominatim.openstreetmap.org/search',
        queryParameters: {
          'q': query,
          'format': 'json',
          'limit': 5,
          'addressdetails': 1,
        },
        options: Options(
          headers: {'User-Agent': 'com.tuempresa.ride_app'},
        ),
      );

      if (!mounted) return;

      setState(() {
        _searchResults = response.data as List<dynamic>;
        _isLoading = false;
      });

      if (_searchResults.isEmpty) {
        setState(() {
          _errorMessage = 'No se encontraron resultados.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error al buscar. Revisa tu conexión.';
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ya NO usamos MaterialApp local, usamos el Scaffold normal
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar destino'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _searchAddress(),
                    decoration: InputDecoration(
                      hintText: 'Ej. Calle 5, Tumaco',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.arrow_forward, color: Colors.blue),
                  onPressed: _searchAddress,
                ),
              ],
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: CircularProgressIndicator(),
            )
          else if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          Expanded(
            child: ListView.builder(
              itemCount: _searchResults.length,
              itemBuilder: (context, index) {
                final result = _searchResults[index];
                final String displayName = result['display_name'] ?? 'Sin nombre';
                final double lat = double.parse(result['lat'].toString());
                final double lon = double.parse(result['lon'].toString());

                return ListTile(
                  leading: const Icon(Icons.location_on, color: Colors.red),
                  title: Text(displayName, maxLines: 2, overflow: TextOverflow.ellipsis),
                  onTap: () {
                    // 👇 Usamos context.pop de go_router y le enviamos el LatLng
                    context.pop(LatLng(lat, lon));
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}