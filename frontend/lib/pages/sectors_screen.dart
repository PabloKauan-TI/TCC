import 'package:flutter/material.dart';
import '../controllers/sector_controller.dart';
import '../core/utils/ui_utils.dart';
import '../widgets/sectors.dart';

class SectorsScreen extends StatefulWidget {
  const SectorsScreen({super.key});

  @override
  State<SectorsScreen> createState() => _SectorsScreenState();
}

class _SectorsScreenState extends State<SectorsScreen> {
  final SectorController _sectorController = SectorController.instance;
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _abrirModalCadastro() {
    _nameController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Cadastrar setor'),
          content: TextField(
            controller: _nameController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Nome',
              hintText: 'Digite o nome do setor',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final nome = _nameController.text.trim();

                if (nome.isEmpty) {
                  UiUtils.showError(context, 'Informe o nome do setor.');
                  return;
                }

                Navigator.pop(dialogContext);

                final success = await _sectorController.createSector(nome);
                if (!mounted) return;

                if (success) {
                  UiUtils.showSuccess(context, 'Setor "$nome" cadastrado com sucesso.');
                } else {
                  UiUtils.showError(
                    context,
                    _sectorController.errorMessage ?? 'Erro ao cadastrar setor.',
                  );
                }
              },
              child: const Text('Cadastrar'),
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
        child: SectorsWidget(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirModalCadastro,
        icon: const Icon(Icons.add),
        label: const Text('Cadastrar'),
      ),
    );
  }
}