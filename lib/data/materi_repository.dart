import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

class BagianMateri {
  const BagianMateri({
    required this.judul,
    this.arab,
    this.terjemah,
    this.poin = const [],
  });

  final String judul;
  final String? arab;
  final String? terjemah;
  final List<String> poin;

  factory BagianMateri.fromJson(Map<String, dynamic> j) => BagianMateri(
    judul: j['judul'] as String,
    arab: j['arab'] as String?,
    terjemah: j['terjemah'] as String?,
    poin: List<String>.from(j['poin'] as List? ?? const []),
  );
}

class Soal {
  const Soal({required this.tanya, required this.pilihan, required this.kunci});

  final String tanya;
  final List<String> pilihan;
  final int kunci;

  factory Soal.fromJson(Map<String, dynamic> j) => Soal(
    tanya: j['tanya'] as String,
    pilihan: List<String>.from(j['pilihan'] as List),
    kunci: j['kunci'] as int,
  );
}

class Bab {
  const Bab({
    required this.id,
    required this.tingkat,
    required this.no,
    required this.elemen,
    required this.judul,
    required this.ringkasan,
    required this.lengkap,
    required this.tujuan,
    required this.bagian,
    required this.aktivitas,
    required this.soal,
  });

  final String id;
  final int tingkat;
  final int no;
  final String elemen;
  final String judul;
  final String ringkasan;
  final bool lengkap;
  final List<String> tujuan;
  final List<BagianMateri> bagian;
  final List<String> aktivitas;
  final List<Soal> soal;

  factory Bab.fromJson(int tingkat, Map<String, dynamic> j) => Bab(
    id: j['id'] as String,
    tingkat: tingkat,
    no: j['no'] as int,
    elemen: j['elemen'] as String,
    judul: j['judul'] as String,
    ringkasan: j['ringkasan'] as String? ?? '',
    lengkap: j['lengkap'] as bool? ?? false,
    tujuan: List<String>.from(j['tujuan'] as List? ?? const []),
    bagian: [
      for (final b in (j['bagian'] as List? ?? const []))
        BagianMateri.fromJson(b as Map<String, dynamic>),
    ],
    aktivitas: List<String>.from(j['aktivitas'] as List? ?? const []),
    soal: [
      for (final s in (j['soal'] as List? ?? const []))
        Soal.fromJson(s as Map<String, dynamic>),
    ],
  );
}

class KelasMateri {
  const KelasMateri({
    required this.tingkat,
    required this.fase,
    required this.bab,
  });

  final int tingkat;
  final String fase;
  final List<Bab> bab;
}

/// Mengubah isi materi.json menjadi daftar materi per tingkat.
List<KelasMateri> parseMateri(String jsonText) {
  final data = jsonDecode(jsonText) as Map<String, dynamic>;
  return [
    for (final k in data['kelas'] as List)
      () {
        final m = k as Map<String, dynamic>;
        final tingkat = m['tingkat'] as int;
        return KelasMateri(
          tingkat: tingkat,
          fase: 'Fase ${m['fase']}',
          bab: [
            for (final b in m['bab'] as List)
              Bab.fromJson(tingkat, b as Map<String, dynamic>),
          ],
        );
      }(),
  ];
}

class MateriRepository {
  MateriRepository._();

  static final MateriRepository instance = MateriRepository._();

  Future<List<KelasMateri>>? _cache;

  Future<List<KelasMateri>> semua() => _cache ??= rootBundle
      .loadString('assets/data/materi.json')
      .then(parseMateri);

  Future<KelasMateri> kelas(int tingkat) async =>
      (await semua()).firstWhere((k) => k.tingkat == tingkat);
}
