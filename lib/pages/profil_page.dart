import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  static const kolomBiodata = [
    (
      label: 'Nama Lengkap',
      ikon: Icons.person_outline,
      tipe: TextInputType.name,
    ),
    (label: 'NIM', ikon: Icons.badge_outlined, tipe: TextInputType.number),
    (label: 'Kelas', ikon: Icons.school_outlined, tipe: TextInputType.text),
    (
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

  List<String> get isian =>
      pengendali.map((kolom) => kolom.text.trim()).toList();

  @override
  void dispose() {
    for (final kolom in pengendali) {
      kolom.dispose();
    }
    super.dispose();
  }

  void simpanBiodata() {
    biodataTersimpan = isian;
    adaPerubahan.value = false;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Biodata tersimpan.')));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Profil', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 24),
          for (final (indeks, kolom) in kolomBiodata.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextField(
                controller: pengendali[indeks],
                keyboardType: kolom.tipe,
                textInputAction: indeks == kolomBiodata.length - 1
                    ? TextInputAction.done
                    : TextInputAction.next,
                decoration: InputDecoration(
                  labelText: kolom.label,
                  prefixIcon: Icon(kolom.ikon),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) {
                  adaPerubahan.value = !listEquals(isian, biodataTersimpan);
                },
              ),
            ),
          Obx(
            () => FilledButton(
              onPressed: adaPerubahan.value ? simpanBiodata : null,
              child: const Text('Simpan'),
            ),
          ),
        ],
      ),
    );
  }
}
