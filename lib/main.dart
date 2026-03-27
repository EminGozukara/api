import 'package:flutter/material.dart';

import 'models/bilgisayar.dart';
import 'services/bilgisayar_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bilgisayar Parçaları',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const BilgisayarListPage(),
    );
  }
}

class BilgisayarListPage extends StatefulWidget {
  const BilgisayarListPage({super.key});

  @override
  State<BilgisayarListPage> createState() => _BilgisayarListPageState();
}

class _BilgisayarListPageState extends State<BilgisayarListPage> {
  final BilgisayarService _service = BilgisayarService();
  bool _loading = false;
  List<Bilgisayar> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await _service.getAll();
      setState(() => _items = list);
    } catch (error) {
      _showError('Liste alınamadı: $error');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _delete(Bilgisayar bilgisayar) async {
    final id = bilgisayar.id;
    if (id == null) return;

    setState(() => _loading = true);
    try {
      await _service.delete(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kayıt silindi')),
      );
      await _load();
    } catch (error) {
      _showError('Silme başarısız: $error');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _openForm({Bilgisayar? bilgisayar}) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BilgisayarFormPage(bilgisayar: bilgisayar),
      ),
    );

    if (result == true) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bilgisayar Parçaları'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Yeni Ekle'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _buildList(),
      ),
    );
  }

  Widget _buildList() {
    if (_loading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_items.isEmpty) {
      return ListView(
        padding: EdgeInsets.all(16),
        children: [Text('Henüz kayıt yok.')],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = _items[index];
        return Card(
          child: ListTile(
            title: Text(item.ad),
            subtitle: Text(
              'RAM: ${item.ram}GB • CPU: ${item.cpu} • GPU: ${item.gpu}\n'
              'Disk: ${item.disk} • Fiyat: ${item.fiyat.toStringAsFixed(2)} TL',
            ),
            isThreeLine: true,
            trailing: Wrap(
              spacing: 4,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: _loading ? null : () => _openForm(bilgisayar: item),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _loading ? null : () => _delete(item),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class BilgisayarFormPage extends StatefulWidget {
  const BilgisayarFormPage({super.key, this.bilgisayar});

  final Bilgisayar? bilgisayar;

  @override
  State<BilgisayarFormPage> createState() => _BilgisayarFormPageState();
}

class _BilgisayarFormPageState extends State<BilgisayarFormPage> {
  final BilgisayarService _service = BilgisayarService();
  final TextEditingController _adController = TextEditingController();
  final TextEditingController _ramController = TextEditingController();
  final TextEditingController _cpuController = TextEditingController();
  final TextEditingController _gpuController = TextEditingController();
  final TextEditingController _diskController = TextEditingController();
  final TextEditingController _fiyatController = TextEditingController();

  bool _loading = false;

  bool get _isEdit => widget.bilgisayar != null;

  @override
  void initState() {
    super.initState();
    final bilgisayar = widget.bilgisayar;
    if (bilgisayar != null) {
      _adController.text = bilgisayar.ad;
      _ramController.text = bilgisayar.ram.toString();
      _cpuController.text = bilgisayar.cpu;
      _gpuController.text = bilgisayar.gpu;
      _diskController.text = bilgisayar.disk;
      _fiyatController.text = bilgisayar.fiyat.toString();
    }
  }

  @override
  void dispose() {
    _adController.dispose();
    _ramController.dispose();
    _cpuController.dispose();
    _gpuController.dispose();
    _diskController.dispose();
    _fiyatController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _save() async {
    final ram = int.tryParse(_ramController.text.trim());
    final fiyat = double.tryParse(_fiyatController.text.trim());

    if (_adController.text.trim().isEmpty ||
        ram == null ||
        _cpuController.text.trim().isEmpty ||
        _gpuController.text.trim().isEmpty ||
        _diskController.text.trim().isEmpty ||
        fiyat == null) {
      _showError('Lütfen tüm alanları doğru doldur');
      return;
    }

    final model = Bilgisayar(
      id: widget.bilgisayar?.id,
      ad: _adController.text.trim(),
      ram: ram,
      cpu: _cpuController.text.trim(),
      gpu: _gpuController.text.trim(),
      disk: _diskController.text.trim(),
      fiyat: fiyat,
    );

    setState(() => _loading = true);
    try {
      if (_isEdit) {
        await _service.update(model);
      } else {
        await _service.create(model);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      _showError('İşlem başarısız: $error');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Düzenle' : 'Yeni Bilgisayar'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _adController,
              decoration: const InputDecoration(
                labelText: 'Ad',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ramController,
              decoration: const InputDecoration(
                labelText: 'RAM (GB)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cpuController,
              decoration: const InputDecoration(
                labelText: 'CPU',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _gpuController,
              decoration: const InputDecoration(
                labelText: 'GPU',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _diskController,
              decoration: const InputDecoration(
                labelText: 'Disk',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _fiyatController,
              decoration: const InputDecoration(
                labelText: 'Fiyat (TL)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _loading ? null : _save,
              child: Text(_isEdit ? 'Güncelle' : 'Ekle'),
            ),
          ],
        ),
      ),
    );
  }
}
