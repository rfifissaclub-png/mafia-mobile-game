/// Configuration « pro » de la découverte nearby (mDNS).
/// Persistée via [NearbyConfigProvider].
class NearbyConfig {
  const NearbyConfig({
    this.serviceType = '_mafia._udp.local',
    this.scanTimeoutSeconds = 6,
    this.srvLookupTimeoutSeconds = 2,
    this.addressLookupTimeoutSeconds = 1,
    this.rescanIntervalSeconds = 15,
    this.autoRescan = true,
  });

  final String serviceType;
  final int scanTimeoutSeconds;
  final int srvLookupTimeoutSeconds;
  final int addressLookupTimeoutSeconds;
  final int rescanIntervalSeconds;
  final bool autoRescan;

  Duration get scanTimeout => Duration(seconds: scanTimeoutSeconds);
  Duration get srvLookupTimeout => Duration(seconds: srvLookupTimeoutSeconds);
  Duration get addressLookupTimeout => Duration(seconds: addressLookupTimeoutSeconds);
  Duration get rescanInterval => Duration(seconds: rescanIntervalSeconds);

  NearbyConfig copyWith({
    String? serviceType,
    int? scanTimeoutSeconds,
    int? srvLookupTimeoutSeconds,
    int? addressLookupTimeoutSeconds,
    int? rescanIntervalSeconds,
    bool? autoRescan,
  }) {
    return NearbyConfig(
      serviceType: serviceType ?? this.serviceType,
      scanTimeoutSeconds: scanTimeoutSeconds ?? this.scanTimeoutSeconds,
      srvLookupTimeoutSeconds: srvLookupTimeoutSeconds ?? this.srvLookupTimeoutSeconds,
      addressLookupTimeoutSeconds: addressLookupTimeoutSeconds ?? this.addressLookupTimeoutSeconds,
      rescanIntervalSeconds: rescanIntervalSeconds ?? this.rescanIntervalSeconds,
      autoRescan: autoRescan ?? this.autoRescan,
    );
  }

  Map<String, dynamic> toJson() => {
        'serviceType': serviceType,
        'scanTimeoutSeconds': scanTimeoutSeconds,
        'srvLookupTimeoutSeconds': srvLookupTimeoutSeconds,
        'addressLookupTimeoutSeconds': addressLookupTimeoutSeconds,
        'rescanIntervalSeconds': rescanIntervalSeconds,
        'autoRescan': autoRescan,
      };

  static NearbyConfig fromJson(Map<String, dynamic>? json) {
    if (json == null) return const NearbyConfig();
    return NearbyConfig(
      serviceType: json['serviceType'] as String? ?? '_mafia._udp.local',
      scanTimeoutSeconds: (json['scanTimeoutSeconds'] as num?)?.toInt() ?? 6,
      srvLookupTimeoutSeconds: (json['srvLookupTimeoutSeconds'] as num?)?.toInt() ?? 2,
      addressLookupTimeoutSeconds: (json['addressLookupTimeoutSeconds'] as num?)?.toInt() ?? 1,
      rescanIntervalSeconds: (json['rescanIntervalSeconds'] as num?)?.toInt() ?? 15,
      autoRescan: json['autoRescan'] as bool? ?? true,
    );
  }
}
