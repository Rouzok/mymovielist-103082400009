import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/film_helper.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key, this.helper = const FilmHelper()});

  final FilmHelper helper;

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  static const kolomBiodata = [
    (
      kunci: 'namaLengkap',
      label: 'Nama Lengkap',
      ikon: Icons.person_outline,
      tipe: TextInputType.name,
    ),
    (
      kunci: 'namaPublik',
      label: 'Nama Tampilan Publik',
      ikon: Icons.account_circle_outlined,
      tipe: TextInputType.name,
    ),
    (
      kunci: 'nim',
      label: 'NIM',
      ikon: Icons.badge_outlined,
      tipe: TextInputType.number,
    ),
    (
      kunci: 'kelas',
      label: 'Kelas',
      ikon: Icons.school_outlined,
      tipe: TextInputType.text,
    ),
    (
      kunci: 'email',
      label: 'Email',
      ikon: Icons.email_outlined,
      tipe: TextInputType.emailAddress,
    ),
  ];
  final pengendali = List.generate(
    kolomBiodata.length,
    (_) => TextEditingController(),
  );
  List<String> biodataTersimpan = List.filled(kolomBiodata.length, '');
  final adaPerubahan = false.obs;
  final menyimpan = false.obs;
  final gagalSimpan = false.obs;
  bool memuat = true;
  bool gagalMuat = false;

  List<String> get isian =>
      pengendali.map((kolom) => kolom.text.trim()).toList();

  @override
  void initState() {
    super.initState();
    muatBiodata();
  }

  Future<void> muatBiodata() async {
    setState(() {
      memuat = true;
      gagalMuat = false;
    });
    try {
      final data = await widget.helper.bacaProfil();
      if (mounted) {
        setState(() {
          biodataTersimpan = [
            for (final kolom in kolomBiodata) data[kolom.kunci] ?? '',
          ];
          memuat = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          gagalMuat = true;
          memuat = false;
        });
      }
    }
  }

  @override
  void dispose() {
    for (final kolom in pengendali) {
      kolom.dispose();
    }
    super.dispose();
  }

  Future<void> simpanBiodata(BuildContext editor) async {
    if (menyimpan.value) return;
    final data = isian;
    menyimpan.value = true;
    gagalSimpan.value = false;
    try {
      await widget.helper.simpanProfil({
        for (final (i, kolom) in kolomBiodata.indexed) kolom.kunci: data[i],
      });
    } catch (_) {
      if (mounted) {
        gagalSimpan.value = true;
        menyimpan.value = false;
      }
      return;
    }
    if (!mounted || !editor.mounted) return;
    setState(() => biodataTersimpan = data);
    Navigator.of(editor).pop();
    menyimpan.value = false;
    adaPerubahan.value = false;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Biodata tersimpan.')));
  }

  @override
  Widget build(BuildContext context) {
    if (memuat) return const Center(child: CircularProgressIndicator());
    if (gagalMuat) {
      return Center(
        child: TextButton(
          onPressed: muatBiodata,
          child: const Text('Gagal memuat profil. Coba lagi'),
        ),
      );
    }
    final tema = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Profil', style: tema.textTheme.headlineSmall),
        const SizedBox(height: 24),
        const Center(
          child: CircleAvatar(
            radius: 40,
            child: Icon(Icons.person_outline, size: 42),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          biodataTersimpan.first.isEmpty
              ? 'Nama belum diisi'
              : biodataTersimpan.first,
          textAlign: TextAlign.center,
          style: tema.textTheme.titleLarge,
        ),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              for (final (i, kolom) in kolomBiodata.indexed.skip(1))
                ListTile(
                  leading: Icon(kolom.ikon),
                  title: Text(kolom.label),
                  subtitle: Text(
                    biodataTersimpan[i].isEmpty
                        ? 'Belum diisi'
                        : biodataTersimpan[i],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit Profil'),
          onPressed: () {
            for (final (i, c) in pengendali.indexed) {
              c.text = biodataTersimpan[i];
            }
            adaPerubahan.value = false;
            gagalSimpan.value = false;
            Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (editor) => Obx(
                  () => PopScope(
                    canPop: !menyimpan.value,
                    child: Scaffold(
                      appBar: AppBar(title: const Text('Edit Profil')),
                      body: formProfil(editor),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget formProfil(BuildContext editor) {
    return Form(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (indeks, kolom) in kolomBiodata.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextField(
                controller: pengendali[indeks],
                enabled: !menyimpan.value,
                keyboardType: kolom.tipe,
                textInputAction: indeks == kolomBiodata.length - 1
                    ? TextInputAction.done
                    : TextInputAction.next,
                decoration: InputDecoration(
                  labelText: kolom.label,
                  prefixIcon: Icon(kolom.ikon),
                  border: const OutlineInputBorder(),
                  helperText: kolom.kunci == 'namaPublik'
                      ? 'Opsional. Nama ini terlihat pada ulasan publik.'
                      : null,
                  helperMaxLines: 2,
                ),
                onChanged: (_) {
                  adaPerubahan.value = !listEquals(isian, biodataTersimpan);
                },
              ),
            ),
          if (gagalSimpan.value)
            Text(
              'Gagal menyimpan profil. Coba lagi.',
              style: TextStyle(color: Theme.of(editor).colorScheme.error),
            ),
          FilledButton(
            onPressed: adaPerubahan.value && !menyimpan.value
                ? () => simpanBiodata(editor)
                : null,
            child: Text(menyimpan.value ? 'Menyimpan…' : 'Simpan'),
          ),
        ],
      ),
    );
  }
}
