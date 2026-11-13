
import 'package:flutter/material.dart';

const Color amareloFunc = Color(0xFFF4D119);
const Color grafiteFunc = Color(0xFF16161C);
const Color brancoFunc = Color(0xFFFEFEFE);
const Color cinzaFunc = Color(0xFF777780);

class Funcionario {
  String nome;
  String usuario;
  String perfil;
  bool ativo;

  Funcionario({
    required this.nome,
    required this.usuario,
    required this.perfil,
    this.ativo = true,
  });
}

class FuncionariosPage extends StatefulWidget {
  const FuncionariosPage({super.key});

  @override
  State<FuncionariosPage> createState() => _FuncionariosPageState();
}

class _FuncionariosPageState extends State<FuncionariosPage> {
  final TextEditingController pesquisaController =
      TextEditingController();

  String filtroPerfil = 'TODOS';

  final List<Funcionario> funcionarios = [
    Funcionario(
      nome: 'Administrador Principal',
      usuario: 'admin',
      perfil: 'ADMIN',
    ),
    Funcionario(
      nome: 'João Silva',
      usuario: 'joao.silva',
      perfil: 'DOCA',
    ),
    Funcionario(
      nome: 'Carlos Oliveira',
      usuario: 'carlos.oliveira',
      perfil: 'DOCA',
    ),
    Funcionario(
      nome: 'Mariana Santos',
      usuario: 'mariana.santos',
      perfil: 'VENDEDOR',
    ),
    Funcionario(
      nome: 'Fernanda Costa',
      usuario: 'fernanda.costa',
      perfil: 'ESCRITÓRIO',
    ),
  ];

  @override
  void dispose() {
    pesquisaController.dispose();
    super.dispose();
  }

  List<Funcionario> get funcionariosFiltrados {
    return funcionarios.where((funcionario) {
      final pesquisa = pesquisaController.text.toLowerCase();

      final correspondePesquisa =
          funcionario.nome.toLowerCase().contains(pesquisa) ||
          funcionario.usuario.toLowerCase().contains(pesquisa);

      final correspondePerfil = filtroPerfil == 'TODOS' ||
          funcionario.perfil == filtroPerfil;

      return correspondePesquisa && correspondePerfil;
    }).toList();
  }

  void abrirFormulario({Funcionario? funcionario}) {
    final nomeController = TextEditingController(
      text: funcionario?.nome ?? '',
    );

    final usuarioController = TextEditingController(
      text: funcionario?.usuario ?? '',
    );

    final senhaController = TextEditingController();

    String perfilSelecionado = funcionario?.perfil ?? 'DOCA';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, atualizarDialog) {
            return AlertDialog(
              title: Text(
                funcionario == null
                    ? 'Novo funcionário'
                    : 'Editar funcionário',
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 420,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: nomeController,
                        decoration: const InputDecoration(
                          labelText: 'Nome completo',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: usuarioController,
                        decoration: const InputDecoration(
                          labelText: 'Usuário de acesso',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: perfilSelecionado,
                        decoration: const InputDecoration(
                          labelText: 'Perfil de acesso',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'ADMIN',
                            child: Text('Administrador'),
                          ),
                          DropdownMenuItem(
                            value: 'VENDEDOR',
                            child: Text('Vendedor'),
                          ),
                          DropdownMenuItem(
                            value: 'ESCRITÓRIO',
                            child: Text('Escritório'),
                          ),
                          DropdownMenuItem(
                            value: 'DOCA',
                            child: Text('Doca'),
                          ),
                        ],
                        onChanged: (valor) {
                          if (valor != null) {
                            atualizarDialog(() {
                              perfilSelecionado = valor;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: senhaController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: funcionario == null
                              ? 'Senha inicial'
                              : 'Nova senha (opcional)',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'DADOS FICTÍCIOS — VERSÃO DE DEMONSTRAÇÃO',
                        style: TextStyle(
                          fontSize: 10,
                          color: cinzaFunc,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: amareloFunc,
                    foregroundColor: grafiteFunc,
                  ),
                  onPressed: () {
                    final nome = nomeController.text.trim();
                    final usuario = usuarioController.text.trim();

                    if (nome.isEmpty || usuario.isEmpty) {
                      return;
                    }

                    setState(() {
                      if (funcionario == null) {
                        funcionarios.add(
                          Funcionario(
                            nome: nome,
                            usuario: usuario,
                            perfil: perfilSelecionado,
                          ),
                        );
                      } else {
                        funcionario.nome = nome;
                        funcionario.usuario = usuario;
                        funcionario.perfil = perfilSelecionado;
                      }
                    });

                    Navigator.pop(context);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text('Cadastro atualizado na demonstração.'),
                      ),
                    );
                  },
                  child: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nomeController.dispose();
      usuarioController.dispose();
      senhaController.dispose();
    });
  }

  void alterarStatus(Funcionario funcionario) {
    setState(() {
      funcionario.ativo = !funcionario.ativo;
    });
  }

  Color corPerfil(String perfil) {
    switch (perfil) {
      case 'ADMIN':
        return const Color(0xFF6554C0);
      case 'VENDEDOR':
        return const Color(0xFF2878B5);
      case 'ESCRITÓRIO':
        return const Color(0xFF16866A);
      default:
        return const Color(0xFF777780);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ativos = funcionarios.where((f) => f.ativo).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                  children: [
                    IconButton(
                      tooltip: 'Voltar ao Dashboard',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: grafiteFunc,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Funcionários',
                          style: TextStyle(
                            color: grafiteFunc,
                            fontSize: 29,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Gerencie usuários e permissões de acesso.',
                          style: TextStyle(color: cinzaFunc),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => abrirFormulario(),
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Novo funcionário'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: amareloFunc,
                      foregroundColor: grafiteFunc,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 17,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  _indicador(
                    'Total de funcionários',
                    funcionarios.length.toString(),
                    Icons.people_outline,
                  ),
                  _indicador(
                    'Usuários ativos',
                    ativos.toString(),
                    Icons.verified_user_outlined,
                  ),
                  _indicador(
                    'Usuários inativos',
                    (funcionarios.length - ativos).toString(),
                    Icons.person_off_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: pesquisaController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Pesquisar por nome ou usuário...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: brancoFunc,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 180,
                    child: DropdownButtonFormField<String>(
                      initialValue: filtroPerfil,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: brancoFunc,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'TODOS',
                          child: Text('Todos os perfis'),
                        ),
                        DropdownMenuItem(
                          value: 'ADMIN',
                          child: Text('Administrador'),
                        ),
                        DropdownMenuItem(
                          value: 'VENDEDOR',
                          child: Text('Vendedor'),
                        ),
                        DropdownMenuItem(
                          value: 'ESCRITÓRIO',
                          child: Text('Escritório'),
                        ),
                        DropdownMenuItem(
                          value: 'DOCA',
                          child: Text('Doca'),
                        ),
                      ],
                      onChanged: (valor) {
                        setState(() {
                          filtroPerfil = valor ?? 'TODOS';
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: brancoFunc,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: funcionariosFiltrados.isEmpty
                      ? const Center(
                          child: Text('Nenhum funcionário encontrado.'),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: funcionariosFiltrados.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 20),
                          itemBuilder: (context, index) {
                            final funcionario =
                                funcionariosFiltrados[index];

                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    const Color(0xFFF0F0F2),
                                child: Text(
                                  funcionario.nome[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: grafiteFunc,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                funcionario.nome,
                                style: const TextStyle(
                                  color: grafiteFunc,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '@${funcionario.usuario}',
                                style: const TextStyle(color: cinzaFunc),
                              ),
                              trailing: Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Chip(
                                    label: Text(funcionario.perfil),
                                    backgroundColor: corPerfil(
                                      funcionario.perfil,
                                    ).withValues(alpha: 0.12),
                                    labelStyle: TextStyle(
                                      color: corPerfil(funcionario.perfil),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Chip(
                                    label: Text(
                                      funcionario.ativo ? 'Ativo' : 'Inativo',
                                    ),
                                    backgroundColor: funcionario.ativo
                                        ? const Color(0xFFE3F4E8)
                                        : const Color(0xFFFBE5E5),
                                    labelStyle: TextStyle(
                                      color: funcionario.ativo
                                          ? Colors.green.shade800
                                          : Colors.red.shade800,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Editar',
                                    onPressed: () => abrirFormulario(
                                      funcionario: funcionario,
                                    ),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                  IconButton(
                                    tooltip: funcionario.ativo
                                        ? 'Desativar'
                                        : 'Ativar',
                                    onPressed: () =>
                                        alterarStatus(funcionario),
                                    icon: Icon(
                                      funcionario.ativo
                                          ? Icons.person_off_outlined
                                          : Icons.person_outline,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'DADOS FICTÍCIOS — VERSÃO DE DEMONSTRAÇÃO',
                style: TextStyle(
                  color: cinzaFunc,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _indicador(String titulo, String valor, IconData icone) {
    return Container(
      width: 210,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: brancoFunc,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icone, color: grafiteFunc, size: 27),
          const SizedBox(width: 13),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                valor,
                style: const TextStyle(
                  color: grafiteFunc,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                titulo,
                style: const TextStyle(
                  color: cinzaFunc,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
