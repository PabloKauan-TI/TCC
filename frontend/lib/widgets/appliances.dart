import 'package:flutter/material.dart';
import '../controllers/appliance_controller.dart';
import '../core/utils/ui_utils.dart';
import '../models/appliance_model.dart';

class AppliancesWidget extends StatefulWidget {
  const AppliancesWidget({super.key});

  @override
  State<AppliancesWidget> createState() => _AppliancesWidgetState();
}

class _AppliancesWidgetState extends State<AppliancesWidget> {
  final ApplianceController _controller = ApplianceController.instance;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (_controller.appliances.isEmpty) {
      _controller.loadAppliances();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _editAppliance(ApplianceModel appliance) {
    final nameCtrl = TextEditingController(text: appliance.name);
    final marcaCtrl = TextEditingController(text: appliance.marca);
    final voltCtrl = TextEditingController(text: appliance.voltage.toStringAsFixed(1));
    final powerCtrl = TextEditingController(text: appliance.power.toStringAsFixed(1));

    showDialog(
      context: context,
      builder: (dialogContext) {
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
              onPressed: () => Navigator.pop(dialogContext),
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

                Navigator.pop(dialogContext);

                final success = await _controller.updateAppliance(appliance.id, {
                  'name': name,
                  'marca': marca,
                  'voltage': voltage,
                  'power': power,
                });

                if (!mounted) return;

                if (success) {
                  UiUtils.showSuccess(context, 'Aparelho atualizado com sucesso!');
                } else {
                  UiUtils.showError(
                    context,
                    _controller.errorMessage ?? 'Erro ao atualizar aparelho.',
                  );
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  void _deleteAppliance(ApplianceModel appliance) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir aparelho'),
          content: Text('Tem certeza que deseja excluir "${appliance.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                final success = await _controller.deleteAppliance(appliance.id);
                if (!mounted) return;

                if (success) {
                  UiUtils.showSuccess(context, 'Aparelho excluído com sucesso.');
                } else {
                  UiUtils.showError(
                    context,
                    _controller.errorMessage ?? 'Erro ao excluir aparelho.',
                  );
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

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        if (_controller.isLoading && _controller.appliances.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (_controller.errorMessage != null && _controller.appliances.isEmpty) {
          return Center(
            child: Column(
              children: [
                Text(
                  _controller.errorMessage!,
                  style: TextStyle(color: scheme.error),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _controller.loadAppliances,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tentar novamente'),
                ),
              ],
            ),
          );
        }

        final search = _searchController.text.toLowerCase().trim();
        final filteredAppliances = _controller.appliances.where((appliance) {
          final name = appliance.name.toLowerCase();
          final marca = appliance.marca.toLowerCase();
          final voltage = appliance.voltage.toString();
          final power = appliance.power.toString();

          return name.contains(search) ||
              marca.contains(search) ||
              voltage.contains(search) ||
              power.contains(search);
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                                appliance.name,
                                style: const TextStyle(fontWeight: FontWeight.w500),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              appliance.marca,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text('${appliance.voltage} V'),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text('${appliance.power} W'),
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
      },
    );
  }
}