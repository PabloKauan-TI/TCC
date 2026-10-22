import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';
import '../core/utils/ui_utils.dart';
import '../models/user_model.dart';

class ProfileWidget extends StatefulWidget {
  const ProfileWidget({super.key});

  @override
  State<ProfileWidget> createState() => _ProfileWidgetState();
}

class _ProfileWidgetState extends State<ProfileWidget> {
  final ProfileController _controller = ProfileController.instance;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _taxaController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;

  bool _changePassword = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  double _previewTaxa = 0.0;

  @override
  void initState() {
    super.initState();
    final user = _controller.profile ?? AuthController.instance.currentUser;

    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _taxaController = TextEditingController(
      text: user != null ? user.taxa.toStringAsFixed(2) : '0.85',
    );
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();

    _previewTaxa = user?.taxa ?? 0.85;

    _taxaController.addListener(_onTaxaChanged);

    // Carrega dados atualizados do backend se ainda não estiverem disponíveis
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.profile == null) {
        _controller.loadProfile().then((_) {
          _populateFieldsFromUser(_controller.profile);
        });
      }
    });
  }

  void _onTaxaChanged() {
    final parsed = double.tryParse(_taxaController.text.replaceAll(',', '.'));
    if (parsed != null && parsed >= 0) {
      if ((_previewTaxa - parsed).abs() > 0.001) {
        setState(() {
          _previewTaxa = parsed;
        });
      }
    }
  }

  void _populateFieldsFromUser(UserModel? user) {
    if (!mounted || user == null) return;
    setState(() {
      _nameController.text = user.name;
      _emailController.text = user.email;
      _taxaController.text = user.taxa.toStringAsFixed(2);
      _previewTaxa = user.taxa;
      _passwordController.clear();
      _confirmPasswordController.clear();
      _changePassword = false;
    });
  }

  @override
  void dispose() {
    _taxaController.removeListener(_onTaxaChanged);
    _nameController.dispose();
    _emailController.dispose();
    _taxaController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) {
      UiUtils.showError(context, 'Por favor, corrija os erros no formulário.');
      return;
    }

    final nome = _nameController.text.trim();
    final email = _emailController.text.trim();
    final normalizedTaxa = _taxaController.text.trim().replaceAll(',', '.');
    final rawDouble = double.tryParse(normalizedTaxa);
    final taxaParsed = rawDouble != null 
        ? double.parse(rawDouble.toStringAsFixed(2)) 
        : null;
    final password = _changePassword ? _passwordController.text.trim() : null;

    if (taxaParsed == null || taxaParsed < 0) {
      UiUtils.showError(context, 'Informe uma taxa de energia válida.');
      return;
    }

    final success = await _controller.updateProfile(
      name: nome,
      email: email,
      taxa: taxaParsed,
      password: (password != null && password.isNotEmpty) ? password : null,
    );

    if (!mounted) return;

    if (success) {
      UiUtils.showSuccess(context, 'Perfil atualizado com sucesso!');
      if (_changePassword) {
        setState(() {
          _changePassword = false;
          _passwordController.clear();
          _confirmPasswordController.clear();
        });
      }
    } else {
      UiUtils.showError(
        context,
        _controller.errorMessage ?? 'Erro ao atualizar dados do perfil.',
      );
    }
  }

  void _handleReset() {
    final user = _controller.profile ?? AuthController.instance.currentUser;
    _populateFieldsFromUser(user);
    UiUtils.showSuccess(context, 'Valores restaurados.');
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar saída'),
        content: const Text('Deseja realmente encerrar sua sessão no sistema?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await AuthController.instance.logout();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final primaryColor = scheme.primary;

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final user = _controller.profile ?? AuthController.instance.currentUser;
        final isLoading = _controller.isLoading;
        final isSaving = _controller.isSaving;

        if (isLoading && user == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 64.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Cabeçalho de Perfil (Hero Banner)
                  _buildHeaderCard(context, user, isSaving),
                  const SizedBox(height: 20),

                  // 2. Card de Dados Cadastrais (name, email, taxa)
                  _buildPersonalDataCard(context, scheme, primaryColor),
                  const SizedBox(height: 20),

                  // 3. Card de Demonstração / Simulador de Tarifa
                  _buildTariffSimulatorCard(context, scheme, primaryColor),
                  const SizedBox(height: 20),

                  // 4. Card de Segurança & Senha
                  _buildSecurityCard(context, scheme, primaryColor),
                  const SizedBox(height: 24),

                  // 5. Botões de Ação
                  _buildActionButtons(context, isSaving),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderCard(BuildContext context, UserModel? user, bool isSaving) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final primaryColor = scheme.primary;
    final displayName = user?.name.isNotEmpty == true ? user!.name : 'Usuário';
    final displayEmail = user?.email.isNotEmpty == true ? user!.email : 'Sem e-mail cadastrado';
    final displayTaxa = user != null ? 'R\$ ${user.taxa.toStringAsFixed(2)}/kWh' : 'R\$ 0,85/kWh';

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            colors: [
              primaryColor.withValues(alpha: 0.15),
              scheme.surface,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(24.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar Circle
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: primaryColor,
                  child: Text(
                    user?.initials ?? 'U',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.verified_user,
                    size: 18,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),

            // User Info Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    displayEmail,
                    style: TextStyle(
                      fontSize: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: primaryColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bolt, size: 14, color: primaryColor),
                            const SizedBox(width: 4),
                            Text(
                              'Tarifa atual: $displayTaxa',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: scheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle, size: 14, color: Colors.green),
                            SizedBox(width: 4),
                            Text(
                              'Conta Ativa',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Reload Button
            IconButton(
              tooltip: 'Atualizar dados do servidor',
              icon: isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
              onPressed: isSaving
                  ? null
                  : () async {
                      await _controller.loadProfile(forceRefresh: true);
                      _populateFieldsFromUser(_controller.profile);
                      if (context.mounted) {
                        UiUtils.showSuccess(context, 'Dados atualizados do servidor.');
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalDataCard(
    BuildContext context,
    ColorScheme scheme,
    Color primaryColor,
  ) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.badge_outlined, color: primaryColor, size: 22),
                const SizedBox(width: 8),
                const Text(
                  'Dados Cadastrais',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Informações associadas à sua conta no sistema de telemetria.',
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
            ),
            const Divider(height: 28),

            // Nome
            Text(
              'Nome Completo',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'Digite seu nome completo',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'O nome completo é obrigatório';
                }
                if (value.trim().length > 255) {
                  return 'O nome deve ter no máximo 255 caracteres';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // E-mail
            Text(
              'Endereço de E-mail',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                hintText: 'exemplo@empresa.com',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'O e-mail é obrigatório';
                }
                final emailPattern = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                if (!emailPattern.hasMatch(value.trim())) {
                  return 'Informe um e-mail válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Tarifa de Energia (taxa)
            Text(
              'Tarifa de Energia Elétrica (R\$ por kWh)',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _taxaController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                hintText: 'Ex: 0.85',
                prefixIcon: const Icon(Icons.bolt_outlined),
                suffixText: 'R\$/kWh',
                helperText:
                    'Taxa contratual utilizada nos cálculos financeiros de consumo e projeção da fatura.',
                helperMaxLines: 2,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.info_outline, size: 20),
                  tooltip: 'Preço cobrado pela distribuidora por cada kilowatt-hora.',
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Tarifa de Energia (R\$/kWh)'),
                        content: const Text(
                          'A taxa informada neste campo representa o custo do kWh cobrado pela sua concessionária de energia elétrica.\n\n'
                          'Ela é utilizada por todos os módulos do Pulse Energy (Dashboard, Relatórios Financeiros e Projeções) para transformar o consumo bruto registrado pelos terminais em reais (R\$).',
                        ),
                        actions: [
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Entendi'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'A taxa de energia é obrigatória';
                }
                final normalized = value.trim().replaceAll(',', '.');
                final parsed = double.tryParse(normalized);
                if (parsed == null || parsed < 0) {
                  return 'Informe um valor numérico válido (ex: 0.85)';
                }
                final decimalRegex = RegExp(r'^\d+(\.\d{1,2})?$');
                if (!decimalRegex.hasMatch(normalized)) {
                  return 'A taxa deve ter no máximo duas casas decimais (ex: 7.50)';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTariffSimulatorCard(
    BuildContext context,
    ColorScheme scheme,
    Color primaryColor,
  ) {
    final taxa = _previewTaxa;
    final double cost100 = 100 * taxa;
    final double cost250 = 250 * taxa;
    final double cost500 = 500 * taxa;

    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calculate_outlined, color: primaryColor, size: 22),
                const SizedBox(width: 8),
                const Text(
                  'Impacto da Tarifa no Sistema',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Simulação em tempo real da aplicação da taxa cadastrada sobre diferentes faixas de consumo mensal:',
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 500;
                final items = [
                  _buildTariffSimItem('100 kWh', cost100, scheme, primaryColor),
                  _buildTariffSimItem('250 kWh', cost250, scheme, primaryColor),
                  _buildTariffSimItem('500 kWh', cost500, scheme, primaryColor),
                ];

                if (isWide) {
                  return Row(
                    children: items
                        .map((widget) => Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                child: widget,
                              ),
                            ))
                        .toList(),
                  );
                } else {
                  return Column(
                    children: items
                        .map((widget) => Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: widget,
                            ))
                        .toList(),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTariffSimItem(
    String kwhLabel,
    double calculatedCost,
    ColorScheme scheme,
    Color primaryColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: scheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.electric_meter, size: 16, color: primaryColor),
              const SizedBox(width: 6),
              Text(
                kwhLabel,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'R\$ ${calculatedCost.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'custo estimado',
            style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityCard(
    BuildContext context,
    ColorScheme scheme,
    Color primaryColor,
  ) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lock_outline, color: primaryColor, size: 22),
                const SizedBox(width: 8),
                const Text(
                  'Segurança & Senha',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Gerencie suas credenciais de autenticação no sistema.',
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
            ),
            const Divider(height: 24),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Desejo alterar minha senha de acesso',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                _changePassword
                    ? 'Preencha a nova senha e confirme abaixo'
                    : 'Mantenha desmarcado para preservar a senha atual',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
              value: _changePassword,
              onChanged: (val) {
                setState(() {
                  _changePassword = val;
                  if (!val) {
                    _passwordController.clear();
                    _confirmPasswordController.clear();
                  }
                });
              },
            ),
            if (_changePassword) ...[
              const SizedBox(height: 12),
              Text(
                'Nova Senha',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  hintText: 'Digite ao menos 8 caracteres alfanuméricos',
                  prefixIcon: const Icon(Icons.password_outlined),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                validator: (value) {
                  if (!_changePassword) return null;
                  if (value == null || value.isEmpty) {
                    return 'Informe a nova senha';
                  }
                  if (value.length < 8) {
                    return 'A senha deve ter no mínimo 8 caracteres';
                  }
                  // O backend Laravel valida 'min:8|AlphaNum'
                  final hasAlphaNumeric = RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value);
                  if (!hasAlphaNumeric) {
                    return 'A senha deve conter apenas letras e números (alfanumérico)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Confirmar Nova Senha',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                decoration: InputDecoration(
                  hintText: 'Confirme a nova senha',
                  prefixIcon: const Icon(Icons.check_circle_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                    },
                  ),
                ),
                validator: (value) {
                  if (!_changePassword) return null;
                  if (value != _passwordController.text) {
                    return 'As senhas informadas não coincidem';
                  }
                  return null;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isSaving) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        // Botão de Logout
        OutlinedButton.icon(
          onPressed: isSaving ? null : _handleLogout,
          icon: const Icon(Icons.logout, size: 18, color: Colors.redAccent),
          label: const Text('Encerrar Sessão', style: TextStyle(color: Colors.redAccent)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.redAccent),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),

        // Botões de Restaurar e Salvar
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton.icon(
              onPressed: isSaving ? null : _handleReset,
              icon: const Icon(Icons.undo, size: 18),
              label: const Text('Descartar'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: isSaving ? null : _handleSave,
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined, size: 18),
              label: Text(isSaving ? 'Salvando...' : 'Salvar Alterações'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
