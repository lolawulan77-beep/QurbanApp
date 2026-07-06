import 'package:flutter/material.dart';
import '../models/app_data.dart';

class TabunganPage extends StatefulWidget {
  const TabunganPage({super.key});

  @override
  State<TabunganPage> createState() => _TabunganPageState();
}

class _TabunganPageState extends State<TabunganPage> {
  final _amountCtrl = TextEditingController();
  final _keteranganCtrl = TextEditingController();
  bool _showSetor = false;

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

  void _setor() {
    final user = AppData.currentUser!;
    final amount = double.tryParse(
        _amountCtrl.text.replaceAll('.', '').replaceAll(',', ''));

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan jumlah yang valid'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      user.saldo += amount;
      user.riwayat.insert(
        0,
        TransaksiModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          keterangan: _keteranganCtrl.text.isEmpty
              ? 'Setor Tabungan'
              : _keteranganCtrl.text,
          jumlah: amount,
          tanggal: DateTime.now(),
          tipe: 'masuk',
        ),
      );
      _amountCtrl.clear();
      _keteranganCtrl.clear();
      _showSetor = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Berhasil menyetor ${_formatRupiah(amount)}'),
        backgroundColor: const Color(0xFF00A86B),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AppData.currentUser!;
    final target =
        user.jenis == 'sapi' ? AppData.targetSapi : AppData.targetKambing;
    final progress = (user.saldo / target).clamp(0.0, 1.0);
    final sisa = (target - user.saldo).clamp(0.0, double.infinity);

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  const Text(
                    'Tabungan Qurbanku',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    user.jenis == 'sapi' ? '🐄' : '🐐',
                    style: const TextStyle(fontSize: 24),
                  ),
                ],
              ),
            ),

            // Saldo Card
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00A86B), Color(0xFF00C47D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Saldo Tabungan',
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(
                    _formatRupiah(user.saldo),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _infoChip('Target', _formatRupiah(target)),
                      const SizedBox(width: 12),
                      _infoChip('Sisa', _formatRupiah(sisa)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${(progress * 100).toStringAsFixed(0)}% tercapai',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),

            // Setor Button
            if (!_showSetor)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => setState(() => _showSetor = true),
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Setor Tabungan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00A86B),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                  ),
                ),
              ),

            // Form Setor
            if (_showSetor)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Form Setor Tabungan',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _showSetor = false),
                          child: const Icon(Icons.close, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text('Jumlah Setor (Rp)',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _inputDec(
                          'Contoh: 500000', Icons.attach_money),
                    ),
                    const SizedBox(height: 12),
                    const Text('Keterangan (opsional)',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _keteranganCtrl,
                      decoration: _inputDec(
                          'Setor bulan...', Icons.notes_outlined),
                    ),
                    const SizedBox(height: 16),
                    // Quick amounts
                    Wrap(
                      spacing: 8,
                      children: [
                        100000,
                        200000,
                        300000,
                        500000,
                      ]
                          .map((a) => GestureDetector(
                                onTap: () =>
                                    _amountCtrl.text = a.toString(),
                                child: Chip(
                                  label: Text(
                                    'Rp ${a ~/ 1000}rb',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF00A86B)),
                                  ),
                                  backgroundColor:
                                      const Color(0xFFE8FFF5),
                                  side: const BorderSide(
                                      color: Color(0xFF00A86B)),
                                  padding: EdgeInsets.zero,
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: _setor,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00A86B),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: const Text('Konfirmasi Setor',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            // Riwayat
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text(
                    'Riwayat Transaksi',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8FFF5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${user.riwayat.length} transaksi',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF00A86B)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            if (user.riwayat.isEmpty)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Column(
                    children: [
                      Text('📭', style: TextStyle(fontSize: 32)),
                      SizedBox(height: 8),
                      Text('Belum ada transaksi',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              )
            else
              ...user.riwayat.map((t) => _transaksiItem(t)),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _transaksiItem(TransaksiModel t) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: t.tipe == 'masuk'
                  ? const Color(0xFFE8FFF5)
                  : const Color(0xFFFFEEEE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              t.tipe == 'masuk'
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              color:
                  t.tipe == 'masuk' ? const Color(0xFF00A86B) : Colors.red,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.keterangan,
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, fontSize: 13)),
                Text(
                  '${t.tanggal.day}/${t.tanggal.month}/${t.tanggal.year}',
                  style:
                      const TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            '${t.tipe == 'masuk' ? '+' : '-'}${_formatRupiah(t.jumlah)}',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: t.tipe == 'masuk'
                  ? const Color(0xFF00A86B)
                  : Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDec(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF00A86B), size: 20),
      filled: true,
      fillColor: const Color(0xFFF8F8F8),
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
        borderSide:
            const BorderSide(color: Color(0xFF00A86B), width: 1.5),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}