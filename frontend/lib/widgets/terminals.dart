import 'package:flutter/material.dart';
import '../controllers/terminal_controller.dart';
import '../core/utils/ui_utils.dart';
import '../models/terminal_model.dart';

class TerminalsWidget extends StatefulWidget {
  const TerminalsWidget({super.key});

  @override
  State<TerminalsWidget> createState() => _TerminalsWidgetState();
}

class _TerminalsWidgetState extends State<TerminalsWidget> {
  final TerminalController _controller = TerminalController.instance;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (_controller.terminals.isEmpty) {
      _controller.loadTerminals();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _editTerminal(TerminalModel terminal) {
    final nameCtrl = TextEditingController(text: terminal.name);
    final macCtrl = TextEditingController(text: terminal.mac);
    final wifiCtrl = TextEditingController(text: terminal.ssid);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Editar terminal'),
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
                  controller: macCtrl,
                  decoration: const InputDecoration(
                    labelText: 'MAC',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: wifiCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Wi-Fi (SSID)',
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
                final mac = macCtrl.text.trim();
                final wifi = wifiCtrl.text.trim();

                if (name.isEmpty || mac.isEmpty || wifi.isEmpty) {
                  return;
                }

                Navigator.pop(dialogContext);

                final success = await _controller.updateTerminal(terminal.id, {
                  'name': name,
                  'mac': mac,
                  'ssid': wifi,
                });

                if (!mounted) return;

                if (success) {
                  UiUtils.showSuccess(context, 'Terminal atualizado com sucesso!');
                } else {
                  UiUtils.showError(
                    context,
                    _controller.errorMessage ?? 'Erro ao atualizar terminal.',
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

  void _deleteTerminal(TerminalModel terminal) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir terminal'),
          content: Text('Tem certeza que deseja excluir "${terminal.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                final success = await _controller.deleteTerminal(terminal.id);
                if (!mounted) return;

                if (success) {
                  UiUtils.showSuccess(context, 'Terminal excluído com sucesso.');
                } else {
                  UiUtils.showError(
                    context,
                    _controller.errorMessage ?? 'Erro ao excluir terminal.',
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
        if (_controller.isLoading && _controller.terminals.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (_controller.errorMessage != null && _controller.terminals.isEmpty) {
          return Center(
            child: Column(
              children: [
                Text(
                  _controller.errorMessage!,
                  style: TextStyle(color: scheme.error),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _controller.loadTerminals,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tentar novamente'),
                ),
              ],
            ),
          );
        }

        final search = _searchController.text.toLowerCase().trim();
        final filteredTerminals = _controller.terminals.where((terminal) {
          final name = terminal.name.toLowerCase();
          final mac = terminal.mac.toLowerCase();
          final wifi = terminal.ssid.toLowerCase();

          return name.contains(search) ||
              mac.contains(search) ||
              wifi.contains(search);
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
                    hintText: 'Buscar terminal...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: 'Limpar busca',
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
                            child: Text(
                              'Nome',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'MAC',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Wi-Fi',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        SizedBox(
                          width: 96,
                          child: Center(
                            child: Text(
                              'Ações',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (final terminal in filteredTerminals)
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              child: Text(
                                terminal.name,
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              terminal.mac,
                              style: const TextStyle(fontFamily: 'monospace'),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.wifi,
                                  size: 20,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    terminal.ssid,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 96,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.analytics_outlined, size: 20),
                                  tooltip: 'Ver Dashboard',
                                  color: scheme.primary,
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      '/terminais/dashboard',
                                      arguments: terminal,
                                    );
                                  },
                                ),
                                PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert, size: 20),
                                  tooltip: 'Mais opções',
                                  onSelected: (value) {
                                    if (value == 'dashboard') {
                                      Navigator.pushNamed(
                                        context,
                                        '/terminais/dashboard',
                                        arguments: terminal,
                                      );
                                    }
                                    if (value == 'edit') {
                                      _editTerminal(terminal);
                                    }
                                    if (value == 'delete') {
                                      _deleteTerminal(terminal);
                                    }
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'dashboard',
                                      child: Row(
                                        children: [
                                          Icon(Icons.analytics_outlined),
                                          SizedBox(width: 12),
                                          Text('Ver Dashboard'),
                                        ],
                                      ),
                                    ),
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
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (filteredTerminals.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Nenhum terminal encontrado.'),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${filteredTerminals.length} terminais encontrados.',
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
