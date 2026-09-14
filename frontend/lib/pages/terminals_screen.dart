import 'package:flutter/material.dart';
import 'package:frontend/widgets/terminals.dart';

class TerminalsScreen extends StatefulWidget {
  const TerminalsScreen({super.key});

  @override
  State<TerminalsScreen> createState() => _TerminalsScreenState();
}

class _TerminalsScreenState extends State<TerminalsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _macController = TextEditingController();
  final TextEditingController _wifiController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // =========================
  // APARELHOS CADASTRADOS
  // =========================
  final List<Map<String, dynamic>> _appliances = [
    {
      'id': 1,
      'name': 'Geladeira',
      'manufacturer': 'Esmaltec',
    },
    {
      'id': 2,
      'name': 'Freezer',
      'manufacturer': 'Consul',
    },
    {
      'id': 3,
      'name': 'Micro-ondas',
      'manufacturer': 'Electrolux',
    },
    {
      'id': 4,
      'name': 'Ar-condicionado',
      'manufacturer': 'LG',
    },
  ];

  int? _selectedApplianceId;

  @override
  void dispose() {
    _nameController.dispose();
    _macController.dispose();
    _wifiController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _abrirModalCadastro() {
    _nameController.clear();
    _macController.clear();
    _wifiController.clear();
    _passwordController.clear();

    setState(() {
      _selectedApplianceId = null;
    });

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text('Cadastrar terminal'),

              content: SizedBox(
                width: 450,

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    // =========================
                    // NOME
                    // =========================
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

                    // =========================
                    // APARELHO
                    // =========================
                    DropdownButtonFormField<int>(
                      value: _selectedApplianceId,
                      decoration: const InputDecoration(
                        labelText: 'Aparelho',
                        prefixIcon: Icon(Icons.electrical_services),
                        border: OutlineInputBorder(),
                      ),

                      hint: const Text(
                        'Selecione um aparelho',
                      ),

                      items: _appliances.map((appliance) {
                        return DropdownMenuItem<int>(
                          value: appliance['id'] as int,
                          child: Text(
                            '${appliance['name']} - ${appliance['manufacturer']}',
                          ),
                        );
                      }).toList(),

                      onChanged: (value) {
                        setModalState(() {
                          _selectedApplianceId = value;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // =========================
                    // MAC
                    // =========================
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

                    // =========================
                    // WI-FI
                    // =========================
                    TextField(
                      controller: _wifiController,
                      decoration: const InputDecoration(
                        labelText: 'Wi-Fi',
                        hintText: 'Nome da rede Wi-Fi (SSID)',
                        prefixIcon: Icon(Icons.wifi),
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // =========================
                    // SENHA
                    // =========================
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Senha',
                        hintText: 'Senha da rede Wi-Fi',
                        prefixIcon: Icon(Icons.lock),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),

              // =========================
              // BOTÕES
              // =========================
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancelar'),
                ),

                FilledButton.icon(
                  onPressed: () {
                    final name = _nameController.text.trim();
                    final mac = _macController.text.trim();
                    final wifi = _wifiController.text.trim();
                    final password = _passwordController.text.trim();

                    if (name.isEmpty ||
                        mac.isEmpty ||
                        wifi.isEmpty ||
                        password.isEmpty ||
                        _selectedApplianceId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Preencha todos os campos.',
                          ),
                        ),
                      );

                      return;
                    }

                    // Recupera o aparelho selecionado
                    final selectedAppliance = _appliances.firstWhere(
                      (appliance) =>
                          appliance['id'] == _selectedApplianceId,
                    );

                    print('Nome: $name');
                    print('Aparelho: ${selectedAppliance['name']}');
                    print(
                      'Fabricante: ${selectedAppliance['manufacturer']}',
                    );
                    print('MAC: $mac');
                    print('Wi-Fi: $wifi');
                    print('Senha: $password');

                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Terminal "$name" cadastrado com sucesso.',
                        ),
                      ),
                    );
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

      // =========================
      // BOTÃO FLUTUANTE
      // =========================
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirModalCadastro,
        icon: const Icon(Icons.add),
        label: const Text('Cadastrar'),
      ),
    );
  }
}