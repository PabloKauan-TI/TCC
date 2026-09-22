import 'package:flutter/material.dart';
import '../services/aparelho_service.dart';

class AppliancesWidget extends StatefulWidget {
  const AppliancesWidget({super.key});

  @override
  State<AppliancesWidget> createState() => AppliancesWidgetState();
}

class AppliancesWidgetState extends State<AppliancesWidget> {
  final AparelhoService _aparelhoService = AparelhoService();
  final TextEditingController _searchController = TextEditingController();

  List<dynamic> _appliances = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    carregarAparelhos();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Busca os aparelhos da API
  Future<void> carregarAparelhos() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _aparelhoService.getAll();
      setState(() {
        _appliances = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao carregar aparelhos: $e';
        _isLoading = false;
      });
    }
  }

  /// Modal e chamada de Edição
  void _editAppliance(Map<String, dynamic> appliance) {
    final nameCtrl = TextEditingController(text: appliance['name']?.toString() ?? '');
    final marcaCtrl = TextEditingController(text: (appliance['marca'] ?? appliance['manufacturer'])?.toString() ?? '');
    final voltCtrl = TextEditingController(text: appliance['voltage']?.toString() ?? '');
    final powerCtrl = TextEditingController(text: appliance['power']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Editar aparelho'),
          content: SizedBox(
            width: 450,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: marcaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Fabricante / Marca',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: voltCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Voltagem (V)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: powerCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Potência (W)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final marca = marcaCtrl.text.trim();
                final voltage = double.tryParse(voltCtrl.text.replaceAll(',', '.'));
                final power = double.tryParse(powerCtrl.text.replaceAll(',', '.'));


                if (name.isEmpty || marca.isEmpty || voltage == null || power == null) {
                  return;
                }

                Navigator.pop(context);

                try {
                  await _aparelhoService.update(appliance['id'], {
                    'name': name,
                    'marca': marca,
                    'voltage': voltage.toStringAsFixed(2),
                    'power': power.toStringAsFixed(2),
                  });
                  await carregarAparelhos();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Aparelho atualizado com sucesso!')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erro ao atualizar: $e')),
                    );
                  }
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  /// Modal e chamada de Exclusão
  void _deleteAppliance(Map<String, dynamic> appliance) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir aparelho'),
          content: Text('Tem certeza que deseja excluir "${appliance['name']}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);
                try {
                  await _aparelhoService.delete(appliance['id']);
                  await carregarAparelhos();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Aparelho excluído com sucesso.')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erro ao excluir: $e')),
                    );
                  }
                }
              },
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          children: [
            Text(_errorMessage!, style: TextStyle(color: scheme.error)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: carregarAparelhos,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    final search = _searchController.text.toLowerCase().trim();
    final filteredAppliances = _appliances.where((appliance) {
      final name = (appliance['name'] ?? '').toString().toLowerCase();
      final marca = (appliance['marca'] ?? appliance['manufacturer'] ?? '').toString().toLowerCase();
      final voltage = (appliance['voltage'] ?? '').toString().toLowerCase();
      final power = (appliance['power'] ?? '').toString().toLowerCase();

      return name.contains(search) ||
          marca.contains(search) ||
          voltage.contains(search) ||
          power.contains(search);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // CAMPO DE BUSCA
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Buscar aparelho...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                fillColor: scheme.onSecondary,
                filled: true,
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // TABELA DE APARELHOS
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Container(
                color: scheme.surfaceContainerHigh,
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: const Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: EdgeInsets.only(left: 16),
                        child: Text('Nome', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text('Fabricante', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('Voltagem', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('Potência', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    SizedBox(
                      width: 56,
                      child: Center(
                        child: Text('Ações', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),

              for (final appliance in filteredAppliances)
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: scheme.outline.withValues(alpha: 0.5),
                        width: 0.5,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Text(
                            appliance['name']?.toString() ?? '',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          (appliance['marca'] ?? appliance['manufacturer'])?.toString() ?? '',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text('${appliance['voltage']} V'),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text('${appliance['power']} W'),
                      ),
                      SizedBox(
                        width: 56,
                        child: PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          onSelected: (value) {
                            if (value == 'edit') _editAppliance(appliance);
                            if (value == 'delete') _deleteAppliance(appliance);
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_outlined),
                                  SizedBox(width: 12),
                                  Text('Editar'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete_outline),
                                  SizedBox(width: 12),
                                  Text('Deletar'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              if (filteredAppliances.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Nenhum aparelho encontrado.'),
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        Text(
          '${filteredAppliances.length} aparelhos encontrados.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}