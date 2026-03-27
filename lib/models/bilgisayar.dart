class Bilgisayar {
  final int? id;
  final String ad;
  final int ram;
  final String cpu;
  final String gpu;
  final String disk;
  final double fiyat;

  const Bilgisayar({
    this.id,
    required this.ad,
    required this.ram,
    required this.cpu,
    required this.gpu,
    required this.disk,
    required this.fiyat,
  });

  factory Bilgisayar.fromJson(Map<String, dynamic> json) {
    return Bilgisayar(
      id: json['id'] as int?,
      ad: (json['ad'] as String?) ?? '',
      ram: (json['ram'] as num?)?.toInt() ?? 0,
      cpu: (json['cpu'] as String?) ?? '',
      gpu: (json['gpu'] as String?) ?? '',
      disk: (json['disk'] as String?) ?? '',
      fiyat: (json['fiyat'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson({bool includeId = false}) {
    final map = <String, dynamic>{
      'ad': ad,
      'ram': ram,
      'cpu': cpu,
      'gpu': gpu,
      'disk': disk,
      'fiyat': fiyat,
    };
    if (includeId && id != null) {
      map['id'] = id;
    }
    return map;
  }

  Bilgisayar copyWith({
    int? id,
    String? ad,
    int? ram,
    String? cpu,
    String? gpu,
    String? disk,
    double? fiyat,
  }) {
    return Bilgisayar(
      id: id ?? this.id,
      ad: ad ?? this.ad,
      ram: ram ?? this.ram,
      cpu: cpu ?? this.cpu,
      gpu: gpu ?? this.gpu,
      disk: disk ?? this.disk,
      fiyat: fiyat ?? this.fiyat,
    );
  }
}
