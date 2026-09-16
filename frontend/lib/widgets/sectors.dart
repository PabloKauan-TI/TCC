import 'package:flutter/material.dart';

class SectorsWidget extends StatefulWidget {
  const SectorsWidget({super.key});

  @override
  State<SectorsWidget> createState() => _SectorsWidgetState();
}

class _SectorsWidgetState extends State<SectorsWidget> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _sectors = [
    {'id': 1, 'name': 'Administração'},
    {'id': 2, 'name': 'Laboratório'},
    {'id': 3, 'name': 'Produção'},
    {'id': 4, 'name': 'Almoxarifado'},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _editSector(Map<String, dynamic> sector) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Editar ${sector['name']}')));
  }

  void _deleteSector(Map<String, dynamic> sector) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir setor'),
          content: Text('Tem certeza que deseja excluir ${sector['name']}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  _sectors.removeWhere((item) => item['id'] == sector['id']);
                });

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Setor excluído com sucesso.')),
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

    final search = _searchController.text.toLowerCase();

    final filteredSectors = _sectors.where((sector) {
      return sector['name'].toString().toLowerCase().contains(search);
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
              onChanged: (_) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Buscar setor...',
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

        // TABELA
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
                      child: Padding(
                        padding: EdgeInsets.only(left: 16),
                        child: Text(
                          'Nome',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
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

              // RESULTADOS FILTRADOS
              for (final sector in filteredSectors)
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
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Text(
                            sector['name'],
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),

                      SizedBox(
                        width: 56,
                        child: PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          tooltip: 'Ações',
                          onSelected: (value) {
                            if (value == 'edit') {
                              _editSector(sector);
                            }

                            if (value == 'delete') {
                              _deleteSector(sector);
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

              // NENHUM RESULTADO
              if (filteredSectors.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Nenhum setor encontrado.'),
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        Text(
          '${filteredSectors.length} setores encontrados.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
