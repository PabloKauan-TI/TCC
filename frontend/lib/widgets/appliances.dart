import 'package:flutter/material.dart';

class AppliancesWidget extends StatefulWidget {
  const AppliancesWidget({super.key});

  @override
  State<AppliancesWidget> createState() => _AppliancesWidgetState();
}

class _AppliancesWidgetState extends State<AppliancesWidget> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _appliances = [
    {
      'id': 1,
      'name': 'Geladeira',
      'manufacturer': 'Esmaltec',
      'voltage': '220 V',
      'power': '145 W',
    },
    {
      'id': 2,
      'name': 'Freezer',
      'manufacturer': 'Consul',
      'voltage': '220 V',
      'power': '145 W',
    },
    {
      'id': 3,
      'name': 'Micro-ondas',
      'manufacturer': 'Electrolux',
      'voltage': '127 V',
      'power': '145 W',
    },
    {
      'id': 4,
      'name': 'Ar-condicionado',
      'manufacturer': 'LG',
      'voltage': '220 V',
      'power': '145 W',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _editAppliance(Map<String, dynamic> appliance) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Editar ${appliance['name']}'),
      ),
    );
  }

  void _deleteAppliance(Map<String, dynamic> appliance) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir aparelho'),
          content: Text(
            'Tem certeza que deseja excluir '
            '${appliance['name']}?',
          ),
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
                  _appliances.removeWhere(
                    (item) => item['id'] == appliance['id'],
                  );
                });

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Aparelho excluído com sucesso.'),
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

    final filteredAppliances = _appliances.where((appliance) {
      final name = appliance['name'].toString().toLowerCase();
      final manufacturer =
          appliance['manufacturer'].toString().toLowerCase();
      final voltage = appliance['voltage'].toString().toLowerCase();
      final power = appliance['power'].toString().toLowerCase();

      return name.contains(search) ||
          manufacturer.contains(search) ||
          voltage.contains(search) ||
          power.contains(search);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // =========================
        // CAMPO DE BUSCA
        // =========================
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 500,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (_) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Buscar aparelho...',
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
                          'Nome',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Fabricante',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Voltagem',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Power',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 56,
                      child: Center(
                        child: Text(
                          'Ações',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // =========================
              // APARELHOS FILTRADOS
              // =========================
              for (final appliance in filteredAppliances)
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: scheme.outlineVariant,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      // NOME
                      Expanded(
                        flex: 3,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Text(
                            appliance['name'],
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),

                      // FABRICANTE
                      Expanded(
                        flex: 3,
                        child: Text(
                          appliance['manufacturer'],
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      // VOLTAGEM
                      Expanded(
                        flex: 2,
                        child: Row(
                          children: [
                            const SizedBox(width: 8),
                            Text(appliance['voltage']),
                          ],
                        ),
                      ),

                      // POWER
                      Expanded(
                        flex: 2,
                        child: Row(
                          children: [
                            const SizedBox(width: 8),
                            Text(appliance['power']),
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
                              _editAppliance(appliance);
                            }

                            if (value == 'delete') {
                              _deleteAppliance(appliance);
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
              if (filteredAppliances.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Nenhum aparelho encontrado.',
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // =========================
        // CONTADOR
        // =========================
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