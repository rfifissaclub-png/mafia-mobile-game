import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/glow_background.dart';
import '../../../shared/widgets/glow_card.dart';
import '../domain/local_discovery_service.dart';
import '../domain/mdns_discovery_service.dart';
import '../domain/nearby_config.dart';
import '../domain/nearby_config_provider.dart';

/// Page locale : découverte mDNS, liste des hôtes, créer une partie, config pro (timeouts, auto-rescan).
class LocalDiscoveryScreen extends ConsumerStatefulWidget {
  const LocalDiscoveryScreen({super.key});

  @override
  ConsumerState<LocalDiscoveryScreen> createState() => _LocalDiscoveryScreenState();
}

class _LocalDiscoveryScreenState extends ConsumerState<LocalDiscoveryScreen> {
  bool _searching = true;
  List<HostEntry> _hosts = [];
  StreamSubscription<List<HostEntry>>? _sub;
  Timer? _rescanTimer;
  LocalDiscoveryService? _discovery;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startDiscovery());
  }

  void _startDiscovery() {
    final config = ref.read(nearbyConfigProvider);
    _discovery?.stopScan();
    _discovery = MdnsDiscoveryService(config);
    _sub?.cancel();
    _sub = _discovery!.hosts.listen((list) {
      if (mounted) setState(() => _hosts = list);
    });
    setState(() => _searching = true);
    _discovery!.startScan();
    _scheduleSearchEnd(config.scanTimeout);
    if (config.autoRescan) _scheduleRescan(config.rescanInterval);
  }

  void _scheduleSearchEnd(Duration timeout) {
    Future.delayed(timeout, () {
      if (mounted) setState(() => _searching = false);
    });
  }

  void _scheduleRescan(Duration interval) {
    _rescanTimer?.cancel();
    _rescanTimer = Timer(interval, () {
      if (!mounted) return;
      final config = ref.read(nearbyConfigProvider);
      if (config.autoRescan) _startDiscovery();
    });
  }

  @override
  void dispose() {
    _rescanTimer?.cancel();
    _sub?.cancel();
    _discovery?.stopScan();
    super.dispose();
  }

  void _createParty() {
    context.push('/${AppConstants.routeLobby}?roomId=local-host&host=true');
  }

  void _join(HostEntry host) {
    final serverUrl = host.address != null && host.port != null
        ? 'http://${host.address}:${host.port}'
        : null;
    final uri = Uri(
      path: '/${AppConstants.routeLobby}',
      queryParameters: {
        'roomId': host.roomId,
        'host': 'false',
        if (serverUrl != null) 'serverUrl': serverUrl,
      },
    );
    context.push(uri.toString());
  }

  void _openConfigPro() {
    final config = ref.read(nearbyConfigProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _NearbyConfigSheet(
        initial: config,
        onSave: (c) async {
          final navigator = Navigator.of(context);
          await ref.read(nearbyConfigProvider.notifier).save(c);
          if (context.mounted) navigator.pop();
          _startDiscovery();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Partie locale'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: 'Config pro',
            onPressed: _openConfigPro,
          ),
        ],
      ),
      body: GlowBackground(
        child: RefreshIndicator(
          onRefresh: () async {
            _startDiscovery();
            await Future.delayed(const Duration(milliseconds: 500));
          },
          color: AppTheme.primaryAmber,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryAmber.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(Icons.wifi_find_rounded, size: 32, color: AppTheme.primaryAmber),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Rejoindre une partie locale',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                        color: Colors.white,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Même réseau Wi‑Fi • mDNS _mafia._udp',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Colors.white54,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Les hôtes qui annoncent le service apparaissent ci‑dessous. Créez une partie ou rejoignez-en une.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_searching)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: AppTheme.primaryAmber),
                        const SizedBox(height: 16),
                        const Text('Recherche mDNS en cours…'),
                      ],
                    ),
                  ),
                )
              else if (_hosts.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.wifi_find_rounded, size: 64, color: Colors.white24),
                          const SizedBox(height: 16),
                          Text(
                            'Aucune partie trouvée',
                            style: Theme.of(context).textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Vérifiez que vous êtes sur le même Wi‑Fi que l’hôte, ou créez une partie.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white54),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          OutlinedButton.icon(
                            onPressed: () => _startDiscovery(),
                            icon: const Icon(Icons.refresh_rounded, size: 20),
                            label: const Text('Relancer la recherche'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final h = _hosts[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GlowCard(
                            onTap: () => _join(h),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              leading: CircleAvatar(
                                backgroundColor: AppTheme.primaryAmber.withValues(alpha: 0.2),
                                child: Icon(Icons.wifi_find_rounded, color: AppTheme.primaryAmber),
                              ),
                              title: Text(h.displayName),
                              subtitle: Text(
                                h.address != null && h.port != null
                                    ? '${h.address}:${h.port}'
                                    : h.roomId,
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                            ),
                          ),
                        );
                      },
                      childCount: _hosts.length,
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _createParty,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Créer une partie'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NearbyConfigSheet extends StatefulWidget {
  const _NearbyConfigSheet({required this.initial, required this.onSave});

  final NearbyConfig initial;
  final void Function(NearbyConfig) onSave;

  @override
  State<_NearbyConfigSheet> createState() => _NearbyConfigSheetState();
}

class _NearbyConfigSheetState extends State<_NearbyConfigSheet> {
  late TextEditingController _serviceTypeController;
  late int _scanTimeout;
  late int _srvTimeout;
  late int _addressTimeout;
  late int _rescanInterval;
  late bool _autoRescan;

  @override
  void initState() {
    super.initState();
    _serviceTypeController = TextEditingController(text: widget.initial.serviceType);
    _scanTimeout = widget.initial.scanTimeoutSeconds;
    _srvTimeout = widget.initial.srvLookupTimeoutSeconds;
    _addressTimeout = widget.initial.addressLookupTimeoutSeconds;
    _rescanInterval = widget.initial.rescanIntervalSeconds;
    _autoRescan = widget.initial.autoRescan;
  }

  @override
  void dispose() {
    _serviceTypeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: AppTheme.primaryAmber.withValues(alpha: 0.3)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).padding.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.settings_ethernet_rounded, color: AppTheme.primaryAmber),
                const SizedBox(width: 12),
                Text(
                  'Config pro — Nearby / mDNS',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primaryAmber),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Timeouts et type de service pour la découverte locale.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54),
            ),
            const SizedBox(height: 24),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Type de service mDNS',
                hintText: '_mafia._udp.local',
                border: OutlineInputBorder(),
              ),
              controller: _serviceTypeController,
              onChanged: (_) {},
            ),
            const SizedBox(height: 16),
            _buildSlider('Scan PTR (s)', _scanTimeout, 2, 15, (v) => setState(() => _scanTimeout = v.round())),
            _buildSlider('Lookup SRV (s)', _srvTimeout, 1, 5, (v) => setState(() => _srvTimeout = v.round())),
            _buildSlider('Lookup adresse (s)', _addressTimeout, 1, 3, (v) => setState(() => _addressTimeout = v.round())),
            _buildSlider('Intervalle rescan (s)', _rescanInterval, 5, 60, (v) => setState(() => _rescanInterval = v.round())),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Rescan automatique'),
              subtitle: const Text('Relancer la recherche périodiquement'),
              value: _autoRescan,
              activeTrackColor: AppTheme.primaryAmber.withValues(alpha: 0.5),
              activeThumbColor: AppTheme.primaryAmber,
              onChanged: (v) => setState(() => _autoRescan = v),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                final st = _serviceTypeController.text.trim();
                widget.onSave(NearbyConfig(
                serviceType: st.isEmpty ? '_mafia._udp.local' : st,
                scanTimeoutSeconds: _scanTimeout,
                srvLookupTimeoutSeconds: _srvTimeout,
                addressLookupTimeoutSeconds: _addressTimeout,
                rescanIntervalSeconds: _rescanInterval,
                autoRescan: _autoRescan,
              ));
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider(String label, int value, int min, int max, ValueChanged<double> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 140, child: Text(label, style: const TextStyle(color: Colors.white70))),
          Expanded(
            child: Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max - min,
              activeColor: AppTheme.primaryAmber,
              onChanged: onChanged,
            ),
          ),
          Text('$value', style: TextStyle(color: AppTheme.primaryAmber, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
