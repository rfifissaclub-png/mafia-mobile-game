import 'dart:async';
import 'package:multicast_dns/multicast_dns.dart';
import 'local_discovery_service.dart';
import 'nearby_config.dart';

/// Type de service mDNS par défaut pour les parties MAFIA en local.
const String kMafiaServiceType = '_mafia._udp.local';

/// Implémentation mDNS du [LocalDiscoveryService].
/// Découvre les hôtes qui annoncent le service (configurable via [NearbyConfig]).
/// L'hôte doit publier un PTR + SRV (+ optionnel TXT avec roomId, name).
class MdnsDiscoveryService implements LocalDiscoveryService {
  MdnsDiscoveryService([NearbyConfig? config]) : _config = config ?? const NearbyConfig() {
    _controller = StreamController<List<HostEntry>>.broadcast();
    _controller.add(List.from(_hosts));
  }

  final NearbyConfig _config;
  final List<HostEntry> _hosts = [];
  final Map<String, HostEntry> _byDomain = {};
  late final StreamController<List<HostEntry>> _controller;
  bool _scanning = false;
  MDnsClient? _client;

  @override
  void startScan() {
    if (_scanning) return;
    _scanning = true;
    _hosts.clear();
    _byDomain.clear();
    _controller.add(List.from(_hosts));
    _runDiscovery();
  }

  Future<void> _runDiscovery() async {
    _client ??= MDnsClient();
    try {
      await _client!.start();
    } catch (_) {
      _scanning = false;
      _controller.add(List.from(_hosts));
      return;
    }
    try {
      await for (final PtrResourceRecord ptr in _client!.lookup<PtrResourceRecord>(
        ResourceRecordQuery.serverPointer(_config.serviceType),
        timeout: _config.scanTimeout,
      )) {
        if (!_scanning) break;
        await for (final SrvResourceRecord srv in _client!.lookup<SrvResourceRecord>(
          ResourceRecordQuery.service(ptr.domainName),
          timeout: _config.srvLookupTimeout,
        )) {
          if (!_scanning) break;
          final hostId = ptr.domainName;
          if (_byDomain.containsKey(hostId)) continue;
          String? address = srv.target;
          if (srv.target.endsWith('.local')) {
            try {
              await for (final addr in _client!.lookup<IPAddressResourceRecord>(
                ResourceRecordQuery.addressIPv4(srv.target),
                timeout: _config.addressLookupTimeout,
              )) {
                address = addr.address.address;
                break;
              }
            } catch (_) {}
          }
          final port = srv.port;
          final name = hostId.split('.').first.replaceAll(RegExp(r'[^a-zA-Z0-9\s-]'), ' ').trim();
          final entry = HostEntry(
            hostId: hostId,
            roomId: hostId,
            displayName: name.isEmpty ? 'Partie locale' : name,
            address: address ?? srv.target,
            port: port,
          );
          _byDomain[hostId] = entry;
          _hosts.add(entry);
          _controller.add(List.from(_hosts));
        }
      }
    } catch (_) {}
    _scanning = false;
    _controller.add(List.from(_hosts));
  }

  @override
  void stopScan() {
    _scanning = false;
    _client?.stop();
  }

  @override
  Stream<List<HostEntry>> get hosts => _controller.stream;
}
