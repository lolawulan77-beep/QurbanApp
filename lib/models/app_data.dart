class UserModel {
  final String id;
  final String nama;
  final String noRumah;
  final String noHp;
  final String email;
  final String password;
  double saldo;
  String jenis;
  List<TransaksiModel> riwayat;

  UserModel({
    required this.id,
    required this.nama,
    required this.noRumah,
    required this.noHp,
    required this.email,
    required this.password,
    this.saldo = 0,
    this.jenis = 'kambing',
    List<TransaksiModel>? riwayat,
  }) : riwayat = riwayat ?? [];
}

class TransaksiModel {
  final String id;
  final String keterangan;
  final double jumlah;
  final DateTime tanggal;
  final String tipe;

  TransaksiModel({
    required this.id,
    required this.keterangan,
    required this.jumlah,
    required this.tanggal,
    required this.tipe,
  });
}

class AppData {
  static List<UserModel> users = [
    UserModel(
      id: '001',
      nama: 'Ahmad Fauzi',
      noRumah: 'A-01',
      noHp: '081234567890',
      email: 'ahmad@email.com',
      password: '123456',
      saldo: 1500000,
      jenis: 'sapi',
      riwayat: [
        TransaksiModel(
          id: 't1',
          keterangan: 'Setor Tabungan Bulan Juni',
          jumlah: 500000,
          tanggal: DateTime(2026, 6, 15),
          tipe: 'masuk',
        ),
        TransaksiModel(
          id: 't2',
          keterangan: 'Setor Tabungan Bulan Mei',
          jumlah: 500000,
          tanggal: DateTime(2026, 5, 10),
          tipe: 'masuk',
        ),
        TransaksiModel(
          id: 't3',
          keterangan: 'Setor Tabungan Bulan April',
          jumlah: 500000,
          tanggal: DateTime(2026, 4, 5),
          tipe: 'masuk',
        ),
      ],
    ),
    UserModel(
      id: '002',
      nama: 'Siti Rahayu',
      noRumah: 'B-03',
      noHp: '085678901234',
      email: 'siti@email.com',
      password: '123456',
      saldo: 900000,
      jenis: 'kambing',
      riwayat: [
        TransaksiModel(
          id: 't4',
          keterangan: 'Setor Tabungan Bulan Juni',
          jumlah: 300000,
          tanggal: DateTime(2026, 6, 12),
          tipe: 'masuk',
        ),
        TransaksiModel(
          id: 't5',
          keterangan: 'Setor Tabungan Bulan Mei',
          jumlah: 300000,
          tanggal: DateTime(2026, 5, 8),
          tipe: 'masuk',
        ),
        TransaksiModel(
          id: 't6',
          keterangan: 'Setor Tabungan Bulan April',
          jumlah: 300000,
          tanggal: DateTime(2026, 4, 3),
          tipe: 'masuk',
        ),
      ],
    ),
    UserModel(
      id: '003',
      nama: 'Budi Santoso',
      noRumah: 'C-05',
      noHp: '087890123456',
      email: 'budi@email.com',
      password: '123456',
      saldo: 2100000,
      jenis: 'sapi',
      riwayat: [
        TransaksiModel(
          id: 't7',
          keterangan: 'Setor Tabungan Bulan Juni',
          jumlah: 700000,
          tanggal: DateTime(2026, 6, 10),
          tipe: 'masuk',
        ),
        TransaksiModel(
          id: 't8',
          keterangan: 'Setor Tabungan Bulan Mei',
          jumlah: 700000,
          tanggal: DateTime(2026, 5, 5),
          tipe: 'masuk',
        ),
        TransaksiModel(
          id: 't9',
          keterangan: 'Setor Tabungan Bulan April',
          jumlah: 700000,
          tanggal: DateTime(2026, 4, 1),
          tipe: 'masuk',
        ),
      ],
    ),
  ];

  static UserModel? currentUser;

  static double get totalTabunganRT {
    return users.fold(0, (sum, u) => sum + u.saldo);
  }

  static double get targetSapi => 3500000;
  static double get targetKambing => 1200000;

  static int get jumlahPesertaSapi =>
      users.where((u) => u.jenis == 'sapi').length;
  static int get jumlahPesertaKambing =>
      users.where((u) => u.jenis == 'kambing').length;
}