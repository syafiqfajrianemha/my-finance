/// Menghitung persentase progress tabungan dari nilai terkumpul terhadap target.
///
/// Nilai hasil selalu dalam rentang 0.0 sampai 1.0.
double calculateSavingProgress({
  required double terkumpul,
  required double targetNominal,
}) {
  if (targetNominal <= 0) return 0;
  final rawProgress = terkumpul / targetNominal;
  if (rawProgress < 0) return 0;
  if (rawProgress > 1) return 1;
  return rawProgress;
}

/// Model data untuk tujuan tabungan pengguna.
class SavingGoal {
  final int? id;
  final String namaTujuan;
  final double targetNominal;
  final double terkumpul;
  final DateTime? deadline;

  SavingGoal({
    this.id,
    required this.namaTujuan,
    required this.targetNominal,
    required this.terkumpul,
    this.deadline,
  });

  factory SavingGoal.fromJson(Map<String, dynamic> json) {
    return SavingGoal(
      id: json['id'] as int?,
      namaTujuan: json['nama_tujuan'] as String,
      targetNominal: (json['target_nominal'] as num).toDouble(),
      terkumpul: (json['terkumpul'] as num).toDouble(),
      deadline: json['deadline'] != null
          ? DateTime.parse(json['deadline'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_tujuan': namaTujuan,
      'target_nominal': targetNominal,
      'terkumpul': terkumpul,
      'deadline': deadline?.toIso8601String(),
    };
  }

  double get progress => calculateSavingProgress(
    terkumpul: terkumpul,
    targetNominal: targetNominal,
  );

  SavingGoal copyWith({
    int? id,
    String? namaTujuan,
    double? targetNominal,
    double? terkumpul,
    DateTime? deadline,
  }) {
    return SavingGoal(
      id: id ?? this.id,
      namaTujuan: namaTujuan ?? this.namaTujuan,
      targetNominal: targetNominal ?? this.targetNominal,
      terkumpul: terkumpul ?? this.terkumpul,
      deadline: deadline ?? this.deadline,
    );
  }
}
