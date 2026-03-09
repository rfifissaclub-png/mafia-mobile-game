/// Entrée d'un hôte trouvé en découverte locale (mDNS ou Nearby).
class HostEntry {
  const HostEntry({
    required this.hostId,
    required this.roomId,
    required this.displayName,
    this.address,
    this.port,
  });

  final String hostId;
  final String roomId;
  final String displayName;
  final String? address;
  final int? port;
}

/// Contrat du service de découverte locale (mDNS _mafia._udp ou Nearby Connections).
abstract class LocalDiscoveryService {
  /// Démarre le scan. Les hôtes trouvés sont émis via [hosts].
  void startScan();

  /// Arrête le scan.
  void stopScan();

  /// Stream des hôtes découverts (mise à jour en continu).
  Stream<List<HostEntry>> get hosts;
}
