import 'package:material_ui/material_ui.dart';

class PassengerBottomBar extends StatelessWidget {
  final bool hasDestination;
  final bool hasActiveRide;
  final VoidCallback onSearch;
  final VoidCallback onRideRequest;
  final VoidCallback onClearDestination;

  const PassengerBottomBar({
    super.key,
    required this.hasDestination,
    required this.hasActiveRide,
    required this.onSearch,
    required this.onRideRequest,
    required this.onClearDestination,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
          child: Row(
            children: [
              if (!hasDestination && !hasActiveRide)
                FloatingActionButton(
                  heroTag: 'search_fab',
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.blue[800],
                  elevation: 4,
                  onPressed: onSearch,
                  child: const Icon(Icons.search),
                ),
              if (!hasDestination && !hasActiveRide) const SizedBox(width: 12),

              if (!hasActiveRide)
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: hasDestination
                            ? [Colors.green[700]!, Colors.green[500]!]
                            : [Colors.blue[800]!, Colors.blue[600]!],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: (hasDestination ? Colors.green : Colors.blue).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      icon: Icon(hasDestination ? Icons.navigation : Icons.touch_app),
                      label: Text(
                        hasDestination ? 'Destino seleccionado' : 'Toca el mapa o busca',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                        minimumSize: const Size(0, 56),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: hasDestination ? onRideRequest : onSearch,
                    ),
                  ),
                ),

              if (hasDestination && !hasActiveRide)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: FloatingActionButton(
                    heroTag: 'clear_fab',
                    backgroundColor: Colors.red[700],
                    foregroundColor: Colors.white,
                    elevation: 4,
                    onPressed: onClearDestination,
                    child: const Icon(Icons.close),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}