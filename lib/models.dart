class Rapat {
  final String id;
  final String namaRapat;
  final String pertemuanKe;
  final String tanggal;
  final String status; // berlangsung | selesai

  Rapat({
    required this.id,
    required this.namaRapat,
    required this.pertemuanKe,
    required this.tanggal,
    required this.status,
  });

  factory Rapat.fromJson(Map<String, dynamic> j) => Rapat(
        id: '${j['id'] ?? ''}',
        namaRapat: '${j['namaRapat'] ?? ''}',
        pertemuanKe: '${j['pertemuanKe'] ?? ''}',
        tanggal: '${j['tanggal'] ?? ''}',
        status: '${j['status'] ?? ''}'.toLowerCase(),
      );

  bool get berlangsung => status == 'berlangsung';
}

class RiwayatItem {
  final String tanggal;
  final String jam;
  final String username;
  final String nama;
  final String status;
  final String rapatId;
  final String rapatNama;

  RiwayatItem({
    required this.tanggal,
    required this.jam,
    required this.username,
    required this.nama,
    required this.status,
    required this.rapatId,
    required this.rapatNama,
  });

  factory RiwayatItem.fromJson(Map<String, dynamic> j) => RiwayatItem(
        tanggal: '${j['tanggal'] ?? ''}',
        jam: '${j['jam'] ?? ''}',
        username: '${j['username'] ?? ''}',
        nama: '${j['nama'] ?? ''}',
        status: '${j['status'] ?? ''}',
        rapatId: '${j['rapatId'] ?? ''}',
        rapatNama: '${j['rapatNama'] ?? ''}',
      );
}

class UserItem {
  final String username;
  final String role;
  final String nama;

  UserItem({required this.username, required this.role, required this.nama});

  factory UserItem.fromJson(Map<String, dynamic> j) => UserItem(
        username: '${j['username'] ?? ''}',
        role: '${j['role'] ?? ''}',
        nama: '${j['nama'] ?? ''}',
      );
}
