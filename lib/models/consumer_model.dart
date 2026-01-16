class Consumer {
  final int? id;
  final String name;
  final String email;
  final String phone;
  final String address;

  Consumer({this.id, required this.name, required this.email, required this.phone, required this.address});

  factory Consumer.fromMap(Map<String, dynamic> map) {
    return Consumer(
      id: map['id'],
      name: map['nama_konsumen'] ?? '',
      email: map['email'] ?? '',
      phone: map['telepon'] ?? '',
      address: map['alamat'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nama_konsumen': name,
      'email': email,
      'telepon': phone,
      'alamat': address,
    };
  }
}