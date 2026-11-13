import 'package:flutter/material.dart';

const Color cliAmarelo = Color(0xFFF4D119);
const Color cliGrafite = Color(0xFF16161C);
const Color cliBranco = Color(0xFFFEFEFE);
const Color cliCinza = Color(0xFF777780);
const Color cliFundo = Color(0xFFF3F3F5);

class Cliente {
  final String codigo;
  final String nome;
  final String cidade;
  final String vendedor;
  bool ativo;

  Cliente({
    required this.codigo,
    required this.nome,
    required this.cidade,
    required this.vendedor,
    this.ativo = true,
  });
}

class ClientesPage extends StatefulWidget {
  final String perfilUsuario;

  const ClientesPage({
    super.key,
    this.perfilUsuario = 'ADMIN',
  });

  @override
  State<ClientesPage> createState() => _ClientesPageState();
}

class _ClientesPageState extends State<ClientesPage> {
  final TextEditingController buscaController = TextEditingController();

  String filtro = 'Todos';

  final List<Cliente> clientes = [
    Cliente(
      codigo: '10001',
      nome: 'Cliente Industrial A',
      cidade: 'Santo André - SP',
      vendedor: 'Vendedor 01',
    ),
    Cliente(
      codigo: '10002',
      nome: 'Metalúrgica Exemplo Ltda.',
      cidade: 'São Bernardo do Campo - SP',
      vendedor: 'Vendedor 02',
    ),
    Cliente(
      codigo: '10003',
      nome: 'Indústria Modelo',
      cidade: 'São Paulo - SP',
      vendedor: 'Vendedor 01',
    ),
    Cliente(
      codigo: '10004',
      nome: 'Comercial Demonstração',
      cidade: 'Mauá - SP',
      vendedor: 'Vendedor 03',
      ativo: false,
    ),
    Cliente(
      codigo: '10005',
      nome: 'Empresa Teste',
      cidade: 'Diadema - SP',
      vendedor: 'Vendedor 02',
    ),
  ];

  bool get ehAdmin => widget.perfilUsuario == 'ADMIN';

  bool get temAcesso =>
      widget.perfilUsuario == 'ADMIN' ||
      widget.perfilUsuario == 'ESCRITORIO';

  List<Cliente> get clientesFiltrados {
    final termo = buscaController.text.toLowerCase();

    return clientes.where((cliente) {
      final correspondeBusca =
          cliente.nome.toLowerCase().contains(termo) ||
          cliente.codigo.toLowerCase().contains(termo) ||
          cliente.cidade.toLowerCase().contains(termo);

      final correspondeFiltro = filtro == 'Todos' ||
          (filtro == 'Ativos' && cliente.ativo) ||
          (filtro == 'Inativos' && !cliente.ativo);

      return correspondeBusca && correspondeFiltro;
    }).toList();
  }

  @override
  void dispose() {
    buscaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!temAcesso) {
      return Scaffold(
        backgroundColor: cliFundo,
        appBar: AppBar(
          title: const Text('Clientes'),
          backgroundColor: cliBranco,
        ),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 55, color: cliCinza),
              SizedBox(height: 14),
              Text(
                'Acesso não autorizado',
                style: TextStyle(
                  color: cliGrafite,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Seu perfil não tem permissão para consultar clientes.',
                textAlign: TextAlign.center,
                style: TextStyle(color: cliCinza),
              ),
            ],
          ),
        ),
      );
    }

    final ativos = clientes.where((cliente) => cliente.ativo).length;
    final inativos = clientes.length - ativos;

    return Scaffold(
      backgroundColor: cliFundo,
      appBar: AppBar(
        backgroundColor: cliBranco,
        foregroundColor: cliGrafite,
        elevation: 0,
        title: const Text(
          'Clientes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (ehAdmin)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: FilledButton.icon(
                  onPressed: _importarExcel,
                  style: FilledButton.styleFrom(
                    backgroundColor: cliAmarelo,
                    foregroundColor: cliGrafite,
                  ),
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Importar Excel'),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cadastro de clientes',
              style: TextStyle(
                color: cliGrafite,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Consulte os clientes cadastrados no sistema.',
              style: TextStyle(color: cliCinza, fontSize: 13),
            ),
            const SizedBox(height: 22),

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _indicador('Total de clientes', '${clientes.length}',
                    Icons.people_outline),
                _indicador('Clientes ativos', '$ativos',
                    Icons.check_circle_outline),
                _indicador('Clientes inativos', '$inativos',
                    Icons.person_off_outlined),
              ],
            ),

            const SizedBox(height: 24),

            TextField(
              controller: buscaController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Buscar por código, nome ou cidade...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: cliBranco,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                  borderSide: const BorderSide(color: Color(0xFFE7E7EA)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                  borderSide: const BorderSide(color: Color(0xFFE7E7EA)),
                ),
              ),
            ),

            const SizedBox(height: 14),

            Wrap(
              spacing: 8,
              children: ['Todos', 'Ativos', 'Inativos'].map((opcao) {
                final selecionado = filtro == opcao;

                return ChoiceChip(
                  label: Text(opcao),
                  selected: selecionado,
                  selectedColor: cliAmarelo,
                  onSelected: (_) {
                    setState(() {
                      filtro = opcao;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Lista de clientes',
                    style: TextStyle(
                      color: cliGrafite,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '${clientesFiltrados.length} registro(s)',
                  style: const TextStyle(color: cliCinza, fontSize: 12),
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (clientesFiltrados.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Text(
                    'Nenhum cliente encontrado.',
                    style: TextStyle(color: cliCinza),
                  ),
                ),
              )
            else
              ...clientesFiltrados.map(_cartaoCliente),

            const SizedBox(height: 20),

            const Center(
              child: Text(
                'DADOS FICTÍCIOS — VERSÃO DE DEMONSTRAÇÃO',
                style: TextStyle(
                  color: cliCinza,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _indicador(String titulo, String valor, IconData icone) {
    return Container(
      width: 190,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cliBranco,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE7E7EA)),
      ),
      child: Row(
        children: [
          Icon(icone, color: cliGrafite, size: 25),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valor,
                  style: const TextStyle(
                    color: cliGrafite,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  titulo,
                  style: const TextStyle(color: cliCinza, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartaoCliente(Cliente cliente) {
    return Card(
      color: cliBranco,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: const BorderSide(color: Color(0xFFE7E7EA)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 7,
        ),
        leading: CircleAvatar(
          backgroundColor: cliAmarelo.withValues(alpha: 0.25),
          child: const Icon(Icons.business_outlined, color: cliGrafite),
        ),
        title: Text(
          cliente.nome,
          style: const TextStyle(
            color: cliGrafite,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        subtitle: Text(
          'Código: ${cliente.codigo}  •  ${cliente.cidade}\nVendedor: ${cliente.vendedor}',
          style: const TextStyle(color: cliCinza, fontSize: 11),
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              cliente.ativo ? Icons.check_circle : Icons.cancel,
              color: cliente.ativo
                  ? const Color(0xFF26865C)
                  : const Color(0xFFB65A50),
              size: 19,
            ),
            const SizedBox(height: 4),
            Text(
              cliente.ativo ? 'Ativo' : 'Inativo',
              style: TextStyle(
                color: cliente.ativo
                    ? const Color(0xFF26865C)
                    : const Color(0xFFB65A50),
                fontSize: 10,
              ),
            ),
          ],
        ),
        onTap: () => _detalhesCliente(cliente),
      ),
    );
  }

  void _detalhesCliente(Cliente cliente) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dados do cliente'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _linhaDetalhe('Código', cliente.codigo),
            _linhaDetalhe('Nome', cliente.nome),
            _linhaDetalhe('Cidade', cliente.cidade),
            _linhaDetalhe('Vendedor', cliente.vendedor),
            _linhaDetalhe(
              'Situação',
              cliente.ativo ? 'Ativo' : 'Inativo',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Widget _linhaDetalhe(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: cliCinza,
              fontSize: 11,
            ),
          ),
          Text(
            valor,
            style: const TextStyle(
              color: cliGrafite,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _importarExcel() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'A importação Excel será conectada ao backend em uma próxima etapa.',
        ),
      ),
    );
  }
}
