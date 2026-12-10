import 'package:material_ui/material_ui.dart';
import '../../data/models/ride_model.dart';
import '../../data/datasources/ride_remote_datasource.dart';

class RideHistoryViewModel extends ChangeNotifier {
  final RideRemoteDataSource _dataSource;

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
      // 👇 Ahora el datasource ya devuelve List<RideModel> directamente
      final rides = await _dataSource.getRideHistory();
      
      _rides = rides;
      
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _errorMessage = 'Error al cargar el historial';
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}