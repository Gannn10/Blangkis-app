class ModelKota {
  final String id;
  final String name;
  final String type;

  ModelKota({required this.id, required this.name, required this.type});

  // Factory super kuat: Bisa baca format Komerce, RajaOngkir Asli, atau format ngawur sekalipun
  factory ModelKota.fromJson(Map<String, dynamic> json) {
    return ModelKota(
      // Cek segala kemungkinan nama field ID
      id: json['id']?.toString() ?? 
          json['city_id']?.toString() ?? 
          json['subdistrict_id']?.toString() ?? 
          '0',
      
      // Cek segala kemungkinan nama field Nama Kota
      name: json['label'] ?? 
            json['city_name'] ?? 
            json['name'] ?? 
            json['subdistrict_name'] ?? 
            'Unknown',
      
      // Cek tipe
      type: json['type'] ?? 'Kota',
    );
  }

  // Ini yang tampil di layar
  @override
  String toString() => "$type $name";

  // Penting untuk DropdownSearch
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ModelKota && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}