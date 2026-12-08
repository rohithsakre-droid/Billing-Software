class Customer {
  final int? id;
  final String name;
  final String address;
  final String phone;
  final String gstin;
  final String state;

  const Customer({
    this.id,
    required this.name,
    this.address = '',
    this.phone = '',
    this.gstin = '',
    this.state = '29-Karnataka',
  });

  Customer copyWith({
    int? id,
    String? name,
    String? address,
    String? phone,
    String? gstin,
    String? state,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      gstin: gstin ?? this.gstin,
      state: state ?? this.state,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'gstin': gstin,
      'state': state,
    };
  }

  factory Customer.fromMap(Map<String, Object?> map) {
    return Customer(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      address: map['address'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      gstin: map['gstin'] as String? ?? '',
      state: map['state'] as String? ?? '29-Karnataka',
    );
  }
}
