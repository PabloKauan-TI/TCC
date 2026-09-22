import 'package:flutter/material.dart';
import '../services/aparelho_service.dart';
import '../services/setor_service.dart';
import '../widgets/appliances.dart';

class AppliancesScreen extends StatefulWidget {
  const AppliancesScreen({super.key});

  @override
  State<AppliancesScreen> createState() => _AppliancesScreenState();
}

class _AppliancesScreenState extends State<AppliancesScreen> {
  final AparelhoService _aparelhoService = AparelhoService();
  final SetorService _setorService = SetorService();
  final GlobalKey<AppliancesWidgetState> _appliancesKey = GlobalKey<AppliancesWidgetState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _manufacturerController = TextEditingController();
  final TextEditingController _voltageController = TextEditingController();
  final TextEditingController _powerController = TextEditingController();
  int? _selectedSetorId;

  @override
  void dispose() {
    _nameController.dispose();
    _manufacturerController.dispose();
    _voltageController.dispose();
    _powerController.dispose();
    super.dispose();
  }

  Future<void> _abrirModalCadastro() async {
    _nameController.clear();
    _manufacturerController.clear();
    _voltageController.clear();
    _powerController.clear();
    _selectedSetorId = null;

    // Busca setores para o dropdown
    List<dynamic> setores = [];
    try {
      setores = await _setorService.getAll();
      if (setores.isNotEmpty) {
        _selectedSetorId = setores.first['id'];
      }
    } catch (_) {}

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text('Cadastrar aparelho'),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nome',
                          hintText: 'Ex.: Geladeira',
                          prefixIcon: Icon(Icons.devices),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _manufacturerController,
                        decoration: const InputDecoration(
                          labelText: 'Fabricante / Marca',
                          hintText: 'Ex.: Esmaltec',
                          prefixIcon: Icon(Icons.factory),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _voltageController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Voltagem (V)',
                          hintText: 'Ex.: 220',
                          prefixIcon: Icon(Icons.bolt),
                          suffixText: 'V',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _powerController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Potência (W)',
                          hintText: 'Ex.: 145',
                          prefixIcon: Icon(Icons.power),
                          suffixText: 'W',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (setores.isNotEmpty)
                        DropdownButtonFormField<int>(
                          value: _selectedSetorId,
                          decoration: const InputDecoration(
                            labelText: 'Setor',
                            prefixIcon: Icon(Icons.apartment),
                            border: OutlineInputBorder(),
                          ),
                          items: setores.map<DropdownMenuItem<int>>((s) {
                            return DropdownMenuItem<int>(
                              value: s['id'],
                              child: Text(s['name']?.toString() ?? ''),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setModalState(() => _selectedSetorId = val);
                          },
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                FilledButton.icon(
                  onPressed: () async {
                    final name = _nameController.text.trim();
                    final manufacturer = _manufacturerController.text.trim();
                    final voltage = double.tryParse(_voltageController.text.replaceAll(',', '.'));
                    final power = double.tryParse(_powerController.text.replaceAll(',', '.'));


                    if (name.isEmpty ||
                        manufacturer.isEmpty ||
                        voltage == null ||
                        power == null ||
                        _selectedSetorId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Preencha todos os campos e selecione o setor.')),
                      );
                      return;
                    }

                    Navigator.pop(context);

                    try {
                      await _aparelhoService.create(
                              name: name,
                              power: double.parse(power!.toStringAsFixed(2)),
                              voltage: double.parse(voltage!.toStringAsFixed(2)),
                              marca: manufacturer,
                              setorId: _selectedSetorId!,
                            );

                      _appliancesKey.currentState?.carregarAparelhos();

                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Aparelho "$name" cadastrado com sucesso.')),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Erro ao cadastrar: $e')),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Cadastrar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: AppliancesWidget(key: _appliancesKey),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirModalCadastro,
        icon: const Icon(Icons.add),
        label: const Text('Cadastrar'),
      ),
    );
  }
}