import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/models/ride_model.dart';
import '../../data/datasources/ride_remote_datasource.dart';

class RideHistoryViewModel extends ChangeNotifier {
  final RideRemoteDataSource _dataSource;
  final Dio _dio = DioClient.instance.dio;

  RideHistoryViewModel(this._dataSource);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<RideModel> _rides = [];
  List<RideModel> get rides => _rides;

  Future<void> loadHistory() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final rides = await _dataSource.getRideHistory();
      _rides = rides;
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _errorMessage = 'Error al cargar el historial';
    }
  }

  // 👇 NUEVA FUNCIÓN PARA BORRAR UN VIAJE
  Future<bool> deleteRide(String rideId) async {
    try {
      await _dio.delete('/rides/$rideId');
      
      // Si el backend responde OK, lo quitamos de la lista visualmente
      _rides.removeWhere((ride) => ride.id == rideId);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}