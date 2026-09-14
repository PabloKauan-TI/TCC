import 'package:flutter/material.dart';
import 'package:frontend/widgets/appliances.dart';

class AppliancesScreen extends StatefulWidget {
  const AppliancesScreen({super.key});

  @override
  State<AppliancesScreen> createState() => _AppliancesScreenState();
}

class _AppliancesScreenState extends State<AppliancesScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _manufacturerController = TextEditingController();
  final TextEditingController _voltageController = TextEditingController();
  final TextEditingController _powerController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _manufacturerController.dispose();
    _voltageController.dispose();
    _powerController.dispose();
    super.dispose();
  }

  void _abrirModalCadastro() {
    _nameController.clear();
    _manufacturerController.clear();
    _voltageController.clear();
    _powerController.clear();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cadastrar aparelho'),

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
                    hintText: 'Ex.: Geladeira',
                    prefixIcon: Icon(Icons.devices),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                // =========================
                // FABRICANTE
                // =========================
                TextField(
                  controller: _manufacturerController,
                  decoration: const InputDecoration(
                    labelText: 'Fabricante',
                    hintText: 'Ex.: Esmaltec',
                    prefixIcon: Icon(Icons.factory),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                // =========================
                // VOLTAGEM
                // =========================
                TextField(
                  controller: _voltageController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Voltagem',
                    hintText: 'Ex.: 220',
                    prefixIcon: Icon(Icons.bolt),
                    suffixText: 'V',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                // =========================
                // POWER
                // =========================
                TextField(
                  controller: _powerController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Power',
                    hintText: 'Ex.: 145',
                    prefixIcon: Icon(Icons.power),
                    suffixText: 'W',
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
                final manufacturer = _manufacturerController.text.trim();
                final voltage = double.tryParse(
                  _voltageController.text.replaceAll(',', '.'),
                );

                final power = double.tryParse(
                  _powerController.text.replaceAll(',', '.'),
                );

                if (name.isEmpty ||
                    manufacturer.isEmpty ||
                    voltage == null ||
                    power == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Preencha todos os campos.')),
                  );

                  return;
                }

                // Futuramente enviar para a API
                print('Nome: $name');
                print('Fabricante: $manufacturer');
                print('Voltagem: $voltage V');
                print('Power: $power W');

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Aparelho "$name" cadastrado com sucesso.'),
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: AppliancesWidget(),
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
