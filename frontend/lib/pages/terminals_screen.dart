import 'package:flutter/material.dart';
import '../controllers/appliance_controller.dart';
import '../controllers/sector_controller.dart';
import '../controllers/terminal_controller.dart';
import '../core/utils/ui_utils.dart';
import '../widgets/terminals.dart';

class TerminalsScreen extends StatefulWidget {
  const TerminalsScreen({super.key});

  @override
  State<TerminalsScreen> createState() => _TerminalsScreenState();
}

class _TerminalsScreenState extends State<TerminalsScreen> {
  final TerminalController _terminalController = TerminalController.instance;
  final ApplianceController _applianceController = ApplianceController.instance;
  final SectorController _sectorController = SectorController.instance;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _macController = TextEditingController();
  final TextEditingController _wifiController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  int? _selectedApplianceId;
  int? _selectedSetorId;

  @override
  void dispose() {
    _nameController.dispose();
    _macController.dispose();
    _wifiController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _abrirModalCadastro() async {
    _nameController.clear();
    _macController.clear();
    _wifiController.clear();
    _passwordController.clear();
    _selectedApplianceId = null;
    _selectedSetorId = null;

    if (_applianceController.appliances.isEmpty) {
      await _applianceController.loadAppliances();
    }
    if (_sectorController.sectors.isEmpty) {
      await _sectorController.loadSectors();
    }

    final appliances = _applianceController.appliances;
    final sectors = _sectorController.sectors;

    if (appliances.isNotEmpty) {
      _selectedApplianceId = appliances.first.id;
    }
    if (sectors.isNotEmpty) {
      _selectedSetorId = sectors.first.id;
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            return AlertDialog(
              title: const Text('Cadastrar terminal'),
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
                          hintText: 'Ex.: Terminal 05',
                          prefixIcon: Icon(Icons.devices),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (appliances.isNotEmpty)
                        DropdownButtonFormField<int>(
                          initialValue: _selectedApplianceId,
                          decoration: const InputDecoration(
                            labelText: 'Aparelho',
                            prefixIcon: Icon(Icons.electrical_services),
                            border: OutlineInputBorder(),
                          ),
                          hint: const Text('Selecione um aparelho'),
                          items: appliances.map((appliance) {
                            return DropdownMenuItem<int>(
                              value: appliance.id,
                              child: Text('${appliance.name} (${appliance.marca})'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setModalState(() {
                              _selectedApplianceId = value;
                            });
                          },
                        ),
                      const SizedBox(height: 16),
                      if (sectors.isNotEmpty)
                        DropdownButtonFormField<int>(
                          initialValue: _selectedSetorId,
                          decoration: const InputDecoration(
                            labelText: 'Setor',
                            prefixIcon: Icon(Icons.apartment),
                            border: OutlineInputBorder(),
                          ),
                          hint: const Text('Selecione um setor'),
                          items: sectors.map((sector) {
                            return DropdownMenuItem<int>(
                              value: sector.id,
                              child: Text(sector.name),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setModalState(() {
                              _selectedSetorId = value;
                            });
                          },
                        ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _macController,
                        decoration: const InputDecoration(
                          labelText: 'MAC',
                          hintText: 'Ex.: A4:CF:12:34:56:78',
                          prefixIcon: Icon(Icons.memory),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _wifiController,
                        decoration: const InputDecoration(
                          labelText: 'Wi-Fi (SSID)',
                          hintText: 'Nome da rede Wi-Fi',
                          prefixIcon: Icon(Icons.wifi),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Senha Wi-Fi',
                          hintText: 'Senha da rede Wi-Fi',
                          prefixIcon: Icon(Icons.lock),
                          border: OutlineInputBorder(),
                        ),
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
                    final mac = _macController.text.trim();
                    final wifi = _wifiController.text.trim();
                    final password = _passwordController.text.trim();

                    if (name.isEmpty ||
                        mac.isEmpty ||
                        wifi.isEmpty ||
                        password.isEmpty ||
                        _selectedApplianceId == null ||
                        _selectedSetorId == null) {
                      UiUtils.showError(
                        context,
                        'Preencha todos os campos e selecione aparelho e setor.',
                      );
                      return;
                    }

                    Navigator.pop(dialogContext);

                    final success = await _terminalController.createTerminal(
                      name: name,
                      mac: mac,
                      ssid: wifi,
                      password: password,
                      aparelhoId: _selectedApplianceId!,
                      setorId: _selectedSetorId!,
                    );

                    if (!mounted) return;

                    if (success) {
                      UiUtils.showSuccess(context, 'Terminal "$name" cadastrado com sucesso.');
                    } else {
                      UiUtils.showError(
                        context,
                        _terminalController.errorMessage ?? 'Erro ao cadastrar terminal.',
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
        child: TerminalsWidget(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirModalCadastro,
        icon: const Icon(Icons.add),
        label: const Text('Cadastrar'),
      ),
    );
  }
}