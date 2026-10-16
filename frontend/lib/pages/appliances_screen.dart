import 'package:flutter/material.dart';
import '../controllers/appliance_controller.dart';
import '../controllers/sector_controller.dart';
import '../core/utils/ui_utils.dart';
import '../widgets/appliances.dart';

class AppliancesScreen extends StatefulWidget {
  const AppliancesScreen({super.key});

  @override
  State<AppliancesScreen> createState() => _AppliancesScreenState();
}

class _AppliancesScreenState extends State<AppliancesScreen> {
  final ApplianceController _applianceController = ApplianceController.instance;
  final SectorController _sectorController = SectorController.instance;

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

    if (_sectorController.sectors.isEmpty) {
      await _sectorController.loadSectors();
    }

    final setores = _sectorController.sectors;
    if (setores.isNotEmpty) {
      _selectedSetorId = setores.first.id;
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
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
                          initialValue: _selectedSetorId,
                          decoration: const InputDecoration(
                            labelText: 'Setor',
                            prefixIcon: Icon(Icons.apartment),
                            border: OutlineInputBorder(),
                          ),
                          items: setores.map((s) {
                            return DropdownMenuItem<int>(
                              value: s.id,
                              child: Text(s.name),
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
                  onPressed: () => Navigator.pop(dialogContext),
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
                      UiUtils.showError(
                        context,
                        'Preencha todos os campos e selecione o setor.',
                      );
                      return;
                    }

                    Navigator.pop(dialogContext);

                    final success = await _applianceController.createAppliance(
                      name: name,
                      power: power,
                      voltage: voltage,
                      marca: manufacturer,
                      setorId: _selectedSetorId!,
                    );

                    if (!mounted) return;

                    if (success) {
                      UiUtils.showSuccess(context, 'Aparelho "$name" cadastrado com sucesso.');
                    } else {
                      UiUtils.showError(
                        context,
                        _applianceController.errorMessage ?? 'Erro ao cadastrar aparelho.',
                      );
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
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: AppliancesWidget(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirModalCadastro,
        icon: const Icon(Icons.add),
        label: const Text('Cadastrar'),
      ),
    );
  }
}