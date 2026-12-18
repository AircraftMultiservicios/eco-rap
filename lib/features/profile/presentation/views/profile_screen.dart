import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage.dart';
import 'edit_profile_screen.dart'; // 👈 NUEVO IMPORT

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Cargando...';
  String _email = 'Cargando...';
  String _phone = 'Cargando...';
  String _role = 'passenger';
  double _rating = 5.0;
  String _vehiclePlate = '';
  String _vehicleModel = '';
  String? _profileImageUrl;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final data = await SecureStorage.instance.getUserData();
    final role = await SecureStorage.instance.getUserRole();

    if (!mounted) return;

    setState(() {
      _name = data['name'] ?? 'Sin nombre';
      _email = data['email'] ?? 'Sin correo';
      _phone = data['phone'] ?? 'Sin teléfono';
      _role = role ?? 'passenger';
      _rating = data['rating'] ?? 5.0;
      _vehiclePlate = data['vehiclePlate'] ?? '';
      _vehicleModel = data['vehicleModel'] ?? '';
      _profileImageUrl = data['profileImageUrl'];
    });
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile == null) return;

    setState(() => _isUploading = true);

    try {
      final dio = Dio();
      final bytes = await pickedFile.readAsBytes();
      final fileName = pickedFile.name;

      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: fileName),
        'upload_preset': 'ecorap_avatar',
        'folder': 'avatars',
      });

      final response = await dio.post(
        'https://api.cloudinary.com/v1_1/oldwmewv/image/upload',
        data: formData,
      );

      final imageUrl = response.data['secure_url'] as String;

      await DioClient.instance.dio.put(
        '/auth/avatar',
        data: {'profileImageUrl': imageUrl},
      );

      await SecureStorage.instance.saveUserData(
        name: _name,
        email: _email,
        phone: _phone,
        rating: _rating,
        vehiclePlate: _vehiclePlate,
        vehicleModel: _vehicleModel,
        profileImageUrl: imageUrl,
      );

      if (!mounted) return;
      setState(() {
        _profileImageUrl = imageUrl;
        _isUploading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto actualizada'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al subir la foto: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDriver = _role == 'driver';
    final themeColor = isDriver ? Colors.green[800] : Colors.blue[800];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final updated = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProfileScreen(
                    name: _name,
                    phone: _phone,
                    role: _role,
                    vehiclePlate: _vehiclePlate,
                    vehicleModel: _vehicleModel,
                  ),
                ),
              );
              if (updated == true) {
                _loadUserData();
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        bottom: true,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40),
                decoration: BoxDecoration(
                  color: themeColor,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _isUploading ? null : _pickAndUploadImage,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.white,
                            backgroundImage: _profileImageUrl != null
                                ? NetworkImage(_profileImageUrl!)
                                : null,
                            child: _profileImageUrl == null
                                ? const Icon(Icons.person, size: 60, color: Colors.grey)
                                : null,
                          ),
                          if (_isUploading)
                            const Positioned.fill(
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          const Positioned(
                            bottom: 0,
                            right: 0,
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.white,
                              child: Icon(Icons.camera_alt, size: 18, color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isDriver ? 'Conductor' : 'Pasajero',
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
                child: Column(
                  children: [
                    _buildInfoTile(Icons.email_outlined, 'Correo Electrónico', _email),
                    const SizedBox(height: 16),
                    _buildInfoTile(Icons.phone_outlined, 'Teléfono', _phone),
                    
                    if (isDriver) ...[
                      const SizedBox(height: 16),
                      _buildInfoTile(Icons.pin_outlined, 'Placa del Vehículo', _vehiclePlate.isEmpty ? 'No registrada' : _vehiclePlate),
                      const SizedBox(height: 16),
                      _buildInfoTile(Icons.directions_car_outlined, 'Modelo del Vehículo', _vehicleModel.isEmpty ? 'No registrado' : _vehicleModel),
                    ],
                    
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[900],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey[800]!),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 30),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Calificación', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      _rating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Row(
                                      children: List.generate(5, (index) {
                                        if (index < _rating.floor()) {
                                          return const Icon(Icons.star, color: Colors.amber, size: 16);
                                        } else if (index < _rating) {
                                          return const Icon(Icons.star_half, color: Colors.amber, size: 16);
                                        } else {
                                          return const Icon(Icons.star_border, color: Colors.amber, size: 16);
                                        }
                                      }),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 30),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}