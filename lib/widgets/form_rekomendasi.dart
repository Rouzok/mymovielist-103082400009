import 'package:flutter/material.dart';

import '../models/rekomendasi.dart';

class FormRekomendasi extends StatefulWidget {
  const FormRekomendasi({super.key, this.data, required this.simpan});

  final Rekomendasi? data;
  final Future<void> Function(Rekomendasi) simpan;

  @override
  State<FormRekomendasi> createState() => _FormRekomendasiState();
}

class _FormRekomendasiState extends State<FormRekomendasi> {
  final form = GlobalKey<FormState>();
  final nilai = <String, String>{};
  bool menyimpan = false;
  String? pesan;

  Future<void> kirim() async {
    if (!form.currentState!.validate()) return;
    form.currentState!.save();
    setState(() {
      menyimpan = true;
      pesan = null;
    });
    try {
      await widget.simpan(
        Rekomendasi(
          id: widget.data?.id,
          judul: nilai['Judul']!,
          genre: nilai['Genre']!,
          rating: double.parse(nilai['Rating']!.replaceAll(',', '.')),
          sinopsis: nilai['Sinopsis']!,
          tahunRilis: int.parse(nilai['Tahun rilis']!),
          alasan: nilai['Alasan']!,
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          menyimpan = false;
          pesan = 'Gagal menyimpan rekomendasi. Periksa koneksi dan coba lagi.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    return PopScope(
      canPop: !menyimpan,
      child: AlertDialog(
        scrollable: true,
        title: Text(data == null ? 'Tambah Rekomendasi' : 'Edit Rekomendasi'),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final field in {
                'Judul': data?.judul,
                'Genre': data?.genre,
                'Tahun rilis': data?.tahunRilis.toString(),
                'Rating': data?.rating.toString(),
                'Sinopsis': data?.sinopsis,
                'Alasan': data?.alasan,
              }.entries)
                TextFormField(
                  enabled: !menyimpan,
                  initialValue: field.value,
                  decoration: InputDecoration(labelText: field.key),
                  keyboardType: switch (field.key) {
                    'Tahun rilis' => TextInputType.number,
                    'Rating' => const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    _ => TextInputType.text,
                  },
                  onSaved: (text) => nilai[field.key] = text!.trim(),
                  validator: (text) {
                    final value = text!.trim();
                    if (value.isEmpty) return 'Wajib diisi';
                    if (field.key == 'Tahun rilis' &&
                        !RegExp(r'^[1-9][0-9]{3}$').hasMatch(value)) {
                      return 'Masukkan tahun empat digit';
                    }
                    if (field.key == 'Rating') {
                      final rating = double.tryParse(
                        value.replaceAll(',', '.'),
                      );
                      if (rating == null ||
                          !rating.isFinite ||
                          rating < 0 ||
                          rating > 10) {
                        return 'Rating harus 0–10';
                      }
                    }
                    return null;
                  },
                ),
              if (pesan != null)
                Text(
                  pesan!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: menyimpan ? null : () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          FilledButton(
            onPressed: menyimpan ? null : kirim,
            child: Text(menyimpan ? 'Menyimpan…' : 'SIMPAN'),
          ),
        ],
      ),
    );
  }
}
