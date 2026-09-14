import 'package:flutter/material.dart';

class TerminalsWidget extends StatefulWidget {
  const TerminalsWidget({super.key});

  @override
  State<TerminalsWidget> createState() => _TerminalsWidgetState();
}

class _TerminalsWidgetState extends State<TerminalsWidget> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _terminals = [
    {
      'id': 1,
      'name': 'Terminal 01',
      'mac': 'A4:CF:12:34:56:78',
      'wifi': 'EngenLab',
    },
    {
      'id': 2,
      'name': 'Terminal 02',
      'mac': 'B8:27:EB:45:67:89',
      'wifi': 'UFC_WIFI',
    },
    {
      'id': 3,
      'name': 'Terminal 03',
      'mac': 'CC:50:E3:12:34:56',
      'wifi': 'MinhaRede',
    },
    {
      'id': 4,
      'name': 'Terminal 04',
      'mac': 'DC:A6:32:78:90:12',
      'wifi': 'EngenLab_5G',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _editTerminal(Map<String, dynamic> terminal) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Editar ${terminal['name']}')));
  }

  void _deleteTerminal(Map<String, dynamic> terminal) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir terminal'),
          content: Text('Tem certeza que deseja excluir ${terminal['name']}?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  _terminals.removeWhere(
                    (item) => item['id'] == terminal['id'],
                  );
                });

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Terminal excluído com sucesso.'),
                  ),
                );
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

    // =========================
    // FILTRO DA BUSCA
    // =========================
    final search = _searchController.text.toLowerCase().trim();

    final filteredTerminals = _terminals.where((terminal) {
      final name = terminal['name'].toString().toLowerCase();
      final mac = terminal['mac'].toString().toLowerCase();
      final wifi = terminal['wifi'].toString().toLowerCase();

      return name.contains(search) ||
          mac.contains(search) ||
          wifi.contains(search);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // =========================
        // CAMPO DE BUSCA
        // =========================
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: TextField(
              controller: _searchController,
              onChanged: (_) {
                setState(() {});
              },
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
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // =========================
        // TABELA
        // =========================
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // =========================
              // CABEÇALHO
              // =========================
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
                          'Name',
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
                      width: 56,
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

              // =========================
              // TERMINAIS FILTRADOS
              // =========================
              for (final terminal in filteredTerminals)
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: scheme.outlineVariant),
                    ),
                  ),
                  child: Row(
                    children: [
                      // NAME
                      Expanded(
                        flex: 3,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Text(
                            terminal['name'],
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),

                      // MAC
                      Expanded(
                        flex: 3,
                        child: Text(
                          terminal['mac'],
                          style: const TextStyle(fontFamily: 'monospace'),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      // WI-FI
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
                                terminal['wifi'],
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // AÇÕES
                      SizedBox(
                        width: 56,
                        child: PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          tooltip: 'Ações',
                          onSelected: (value) {
                            if (value == 'edit') {
                              _editTerminal(terminal);
                            }

                            if (value == 'delete') {
                              _deleteTerminal(terminal);
                            }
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

              // =========================
              // NENHUM RESULTADO
              // =========================
              if (filteredTerminals.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Nenhum terminal encontrado.'),
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // =========================
        // CONTADOR
        // =========================
        Text(
          '${filteredTerminals.length} terminais encontrados.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
