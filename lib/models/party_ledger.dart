class PartyTransaction {
  static const String typeReceivable = 'RECEIVABLE'; // Others pay me (+balance)
  static const String typePayable = 'PAYABLE'; // I pay others (-balance)

  final int? id;
  final int partyId;
  final String type; // 'RECEIVABLE' or 'PAYABLE'
  final double amount;
  final String date;
  final String note;
  final String createdAt;

  PartyTransaction({
    this.id,
    required this.partyId,
    required this.type,
    required this.amount,
    required this.date,
    this.note = '',
    String? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  bool get isReceivable => type == typeReceivable;

  double get signedAmount => isReceivable ? amount : -amount;

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'party_id': partyId,
      'type': type,
      'amount': amount,
      'date': date,
      'note': note,
      'created_at': createdAt,
    };
  }

  factory PartyTransaction.fromMap(Map<String, Object?> map) {
    return PartyTransaction(
      id: map['id'] as int?,
      partyId: map['party_id'] as int? ?? 0,
      type: map['type'] as String? ?? typeReceivable,
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      date: map['date'] as String? ?? '',
      note: map['note'] as String? ?? '',
      createdAt: map['created_at'] as String?,
    );
  }
}

class PartyAccount {
  final int? id;
  final String name;
  final String phone;
  final String notes;
  final String createdAt;
  final List<PartyTransaction> transactions;

  PartyAccount({
    this.id,
    required this.name,
    this.phone = '',
    this.notes = '',
    String? createdAt,
    this.transactions = const [],
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  /// Positive = Others pay me (You'll Get).
  /// Negative = I pay others (You'll Give).
  double get netBalance =>
      transactions.fold(0.0, (sum, tx) => sum + tx.signedAmount);

  double get youllGet => netBalance > 0.005 ? netBalance : 0.0;
  double get youllGive => netBalance < -0.005 ? -netBalance : 0.0;

  PartyAccount copyWith({
    int? id,
    String? name,
    String? phone,
    String? notes,
    String? createdAt,
    List<PartyTransaction>? transactions,
  }) {
    return PartyAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      transactions: transactions ?? this.transactions,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'phone': phone,
      'notes': notes,
      'created_at': createdAt,
    };
  }

  factory PartyAccount.fromMap(
    Map<String, Object?> map, {
    List<PartyTransaction> transactions = const [],
  }) {
    return PartyAccount(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      createdAt: map['created_at'] as String?,
      transactions: transactions,
    );
  }
}
