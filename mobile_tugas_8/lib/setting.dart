import 'package:flutter/material.dart';
import 'package:mobile_tugas_8/theme.dart';
import 'package:provider/provider.dart';

class HalamanSetting extends StatefulWidget {
  const HalamanSetting({super.key});

  @override
  State<HalamanSetting> createState() => _HalamanSettingState();
}

class _HalamanSettingState extends State<HalamanSetting> {
  final TextEditingController _namaController = TextEditingController();

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final nama = _namaController.text.trim();

    if (nama.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama tidak boleh kosong')),
      );
      return;
    }

    await context.read<ThemeProvider>().simpanNama(nama);
    _namaController.clear();

    if (!mounted) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nama berhasil disimpan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        leading: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
        title: const Text('Pengaturan Tema'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(50),
                child: Column(
                  children: [
                    Icon(
                      isDark ? Icons.dark_mode : Icons.light_mode,
                      size: 65,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isDark
                          ? 'Mode Gelap Aktif Dinyalakan'
                          : 'Mode Terang Aktif Dinyalakan',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: SwitchListTile(
                secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                title: const Text('Mode Gelap'),
                subtitle: Text(isDark ? 'Aktif' : 'Nonaktif'),
                value: isDark,
                onChanged: (value) {
                  Provider.of<ThemeProvider>(
                    context,
                    listen: false,
                  ).toggleTheme(value);
                },
              ),
            ),
            const SizedBox(height: 10),
            // Nama yang tersimpan (muncul lagi setelah aplikasi dimuat ulang)
            Card(
              child: ListTile(
                leading: const Icon(Icons.person, size: 32),
                title: Text(
                  themeProvider.adaNama
                      ? ' ${themeProvider.nama}'
                      : 'Belum ada nama tersimpan',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text('Nama pengguna'),
                trailing: themeProvider.adaNama
                    ? IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Hapus nama',
                        onPressed: () =>
                            context.read<ThemeProvider>().hapusNama(),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 10),
            // Input nama
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _namaController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _simpan(),
                      decoration: const InputDecoration(
                        labelText: 'Masukkan nama',
                        prefixIcon: Icon(Icons.edit),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _simpan,
                      icon: const Icon(Icons.save),
                      label: const Text('Simpan'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}