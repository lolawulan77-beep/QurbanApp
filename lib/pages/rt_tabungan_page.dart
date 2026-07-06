import 'package:flutter/material.dart';
import '../models/app_data.dart';

class RtTabunganPage extends StatefulWidget {
  const RtTabunganPage({super.key});

  @override
  State<RtTabunganPage> createState() => _RtTabunganPageState();
}

class _RtTabunganPageState extends State<RtTabunganPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  String _formatRupiah(double amount) {
    final str = amount.toStringAsFixed(0);
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
      count++;
    }
    return 'Rp ${buffer.toString().split('').reversed.join()}';
  }

  List<UserModel> _filtered(String? jenis) {
    return AppData.users.where((u) {
      final matchSearch = u.nama.toLowerCase().contains(_search.toLowerCase()) ||
          u.noRumah.toLowerCase().contains(_search.toLowerCase());
      final matchJenis = jenis == null || u.jenis == jenis;
      return matchSearch && matchJenis;
    }).toList()
      ..sort((a, b) => b.saldo.compareTo(a.saldo));
  }

  @override
  Widget build(BuildContext context) {
    final totalRT = AppData.totalTabunganRT;
    final sapiUsers = AppData.users.where((u) => u.jenis == 'sapi').toList();
    final kambingUsers =
        AppData.users.where((u) => u.jenis == 'kambing').toList();
    final totalSapi = sapiUsers.fold(0.0, (s, u) => s + u.saldo);
    final totalKambing = kambingUsers.fold(0.0, (s, u) => s + u.saldo);
    final targetSapiTotal = AppData.targetSapi * sapiUsers.length;
    final targetKambingTotal = AppData.targetKambing * kambingUsers.length;

    return SafeArea(
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            color: const Color(0xFFF5F5F5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tabungan RT-07',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Rekap tabungan seluruh warga',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 14),

                // Total card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00A86B), Color(0xFF007A4D)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Total Terkumpul RT',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 12)),
                              Text(
                                _formatRupiah(totalRT),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${AppData.users.length} Peserta',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _summaryChip('🐄 Sapi',
                              '${sapiUsers.length} org · ${_formatRupiah(totalSapi)}'),
                          const SizedBox(width: 10),
                          _summaryChip('🐐 Kambing',
                              '${kambingUsers.length} org · ${_formatRupiah(totalKambing)}'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Progress sapi
                      _progressRow('🐄 Progress Sapi',
                          totalSapi / (targetSapiTotal > 0 ? targetSapiTotal : 1)),
                      const SizedBox(height: 6),
                      _progressRow('🐐 Progress Kambing',
                          totalKambing / (targetKambingTotal > 0 ? targetKambingTotal : 1)),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Search
                TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Cari nama atau no. rumah...',
                    hintStyle:
                        const TextStyle(color: Colors.grey, fontSize: 13),
                    prefixIcon: const Icon(Icons.search,
                        color: Color(0xFF00A86B), size: 20),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: Color(0xFF00A86B), width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                  ),
                ),

                const SizedBox(height: 10),

                // Tabs
                TabBar(
                  controller: _tabController,
                  labelColor: const Color(0xFF00A86B),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: const Color(0xFF00A86B),
                  indicatorWeight: 2,
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                  tabs: const [
                    Tab(text: 'Semua'),
                    Tab(text: '🐄 Sapi'),
                    Tab(text: '🐐 Kambing'),
                  ],
                ),
              ],
            ),
          ),

          // List
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildList(_filtered(null)),
                _buildList(_filtered('sapi')),
                _buildList(_filtered('kambing')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<UserModel> users) {
    if (users.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('🔍', style: TextStyle(fontSize: 40)),
            SizedBox(height: 8),
            Text('Tidak ada data', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final u = users[index];
        final target =
            u.jenis == 'sapi' ? AppData.targetSapi : AppData.targetKambing;
        final progress = (u.saldo / target).clamp(0.0, 1.0);
        final isCurrentUser = u.id == AppData.currentUser?.id;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: isCurrentUser
                ? Border.all(color: const Color(0xFF00A86B), width: 1.5)
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  // Rank
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: index == 0
                          ? const Color(0xFFFFD700)
                          : index == 1
                              ? const Color(0xFFC0C0C0)
                              : index == 2
                                  ? const Color(0xFFCD7F32)
                                  : const Color(0xFFF0F0F0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: index < 3
                              ? Colors.white
                              : const Color(0xFF666666),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Avatar
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: u.jenis == 'sapi'
                          ? const Color(0xFFE8F5E9)
                          : const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        u.jenis == 'sapi' ? '🐄' : '🐐',
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                u.nama,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isCurrentUser)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF00A86B),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Kamu',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 10),
                                ),
                              ),
                          ],
                        ),
                        Text(
                          'No. ${u.noRumah}',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatRupiah(u.saldo),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: Color(0xFF00A86B),
                        ),
                      ),
                      Text(
                        '${(progress * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: const Color(0xFFF0F0F0),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    progress >= 1.0
                        ? const Color(0xFF00A86B)
                        : const Color(0xFF66C9A0),
                  ),
                  minHeight: 5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryChip(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style:
                    const TextStyle(color: Colors.white70, fontSize: 11)),
            const SizedBox(height: 2),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _progressRow(String label, double value) {
    return Row(
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 5,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(value * 100).clamp(0, 100).toStringAsFixed(0)}%',
          style: const TextStyle(color: Colors.white, fontSize: 11),
        ),
      ],
    );
  }
}