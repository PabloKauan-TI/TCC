import 'package:flutter/material.dart';
import '../services/setor_service.dart';
import '../widgets/sectors.dart';

class SectorsScreen extends StatefulWidget {
  const SectorsScreen({super.key});

  @override
  State<SectorsScreen> createState() => _SectorsScreenState();
}

class _SectorsScreenState extends State<SectorsScreen> {
  final SetorService _setorService = SetorService();
  final GlobalKey<SectorsWidgetState> _sectorsKey = GlobalKey<SectorsWidgetState>();
  final TextEditingController _nameController = TextEditingController();

  void _abrirModalCadastro() {
    _nameController.clear();

    showDialog(
      context: context,
      builder: (context) {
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
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final nome = _nameController.text.trim();

                if (nome.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Informe o nome do setor.')),
                  );
                  return;
                }

                Navigator.pop(context);

                try {
                  await _setorService.create(nome);
                  _sectorsKey.currentState?.carregarSetores();

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Setor "$nome" cadastrado com sucesso.')),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: SectorsWidget(key: _sectorsKey),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirModalCadastro,
        icon: const Icon(Icons.add),
        label: const Text('Cadastrar'),
      ),
    );
  }
}