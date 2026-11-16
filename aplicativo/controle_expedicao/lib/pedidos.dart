
import 'package:flutter/material.dart';

const Color pedAmarelo = Color(0xFFF4D119);
const Color pedGrafite = Color(0xFF16161C);
const Color pedBranco = Color(0xFFFEFEFE);
const Color pedCinza = Color(0xFF777780);
const Color pedFundo = Color(0xFFF3F3F5);


class HistoricoPedido {
  final String campo;
  final String valorAnterior;
  final String valorNovo;
  final String nomeResponsavel;
  final String usuarioResponsavel;
  final DateTime dataHora;

  HistoricoPedido({
    required this.campo,
    required this.valorAnterior,
    required this.valorNovo,
    required this.nomeResponsavel,
    required this.usuarioResponsavel,
    required this.dataHora,
  });
}

class PedidoDemo {
  String cliente;
  String op;
  String notaFiscal;
  int volumes;
  String status;
  DateTime data;
  final List<HistoricoPedido> historico = [];

  PedidoDemo({
    required this.cliente,
    required this.op,
    required this.notaFiscal,
    required this.volumes,
    required this.status,
    required this.data,
  });
}

class PedidosPage extends StatefulWidget {
  const PedidosPage({super.key});

  @override
  State<PedidosPage> createState() => _PedidosPageState();
}

class _PedidosPageState extends State<PedidosPage> {
  final TextEditingController pesquisaController = TextEditingController();
  final TextEditingController opController = TextEditingController();
  final TextEditingController nfController = TextEditingController();
  final TextEditingController volumesController = TextEditingController();

  String filtroStatus = 'TODOS';

  final List<PedidoDemo> pedidos = [
    PedidoDemo(
      cliente: 'Cliente Industrial A',
      op: 'OP2026001',
      notaFiscal: 'NF10025',
      volumes: 3,
      status: 'PENDENTE',
      data: DateTime.now(),
    ),
    PedidoDemo(
      cliente: 'Metalúrgica São Paulo',
      op: 'OP2026002',
      notaFiscal: 'NF10026',
      volumes: 5,
      status: 'EM SEPARAÇÃO',
      data: DateTime.now(),
    ),
    PedidoDemo(
      cliente: 'Indústria ABC',
      op: 'OP2026003',
      notaFiscal: 'NF10027',
      volumes: 2,
      status: 'PRONTO PARA EXPEDIÇÃO',
      data: DateTime.now(),
    ),
    PedidoDemo(
      cliente: 'Comercial Brasil',
      op: 'OP2026004',
      notaFiscal: 'NF10028',
      volumes: 4,
      status: 'ENTREGUE',
      data: DateTime.now(),
    ),
  ];

  @override
  void dispose() {
  pesquisaController.dispose();
  opController.dispose();
  nfController.dispose();
  volumesController.dispose();
  super.dispose();
  }

  List<PedidoDemo> get pedidosFiltrados {
    return pedidos.where((pedido) {
      final pesquisa = pesquisaController.text.toLowerCase();

      final correspondePesquisa =
          pedido.cliente.toLowerCase().contains(pesquisa) ||
          pedido.op.toLowerCase().contains(pesquisa) ||
          pedido.notaFiscal.toLowerCase().contains(pesquisa);

      final correspondeStatus =
          filtroStatus == 'TODOS' ||
          pedido.status == filtroStatus;

      return correspondePesquisa && correspondeStatus;
    }).toList();
  }

  String formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  Color corStatus(String status) {
    switch (status) {
      case 'PENDENTE':
        return const Color(0xFFB7791F);
      case 'EM SEPARAÇÃO':
        return const Color(0xFF2878B5);
      case 'PRONTO PARA EXPEDIÇÃO':
        return const Color(0xFF16866A);
      case 'ENTREGUE':
        return const Color(0xFF267343);
      default:
        return pedCinza;
    }
  }

  Future<void> abrirFormulario({PedidoDemo? pedido}) async {
    opController.text = pedido?.op ?? '';
    nfController.text = pedido?.notaFiscal ?? '';
    volumesController.text = pedido?.volumes.toString() ?? '';

    final formKey = GlobalKey<FormState>();

    final clientes = [
      'Cliente Industrial A',
      'Metalúrgica São Paulo',
      'Indústria ABC',
      'Comercial Brasil',
    ];

    String clienteSelecionado =
    pedido != null && clientes.contains(pedido.cliente)
        ? pedido.cliente
        : clientes.first;

    final novoPedido = await showDialog<PedidoDemo>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, atualizarDialog) {
            return AlertDialog(
              title: const Text('Novo pedido'),
              content: SizedBox(
                width: 430,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: clienteSelecionado,
                          decoration: const InputDecoration(
                            labelText: 'Cliente',
                            border: OutlineInputBorder(),
                          ),
                          items: clientes.map((cliente) {
                            return DropdownMenuItem(
                              value: cliente,
                              child: Text(cliente),
                            );
                          }).toList(),
                          onChanged: (valor) {
                            if (valor != null) {
                              atualizarDialog(() {
                                clienteSelecionado = valor;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: opController,
                          decoration: const InputDecoration(
                            labelText: 'OP interna',
                            border: OutlineInputBorder(),
                          ),
                          validator: (valor) {
                            if (valor == null || valor.trim().isEmpty) {
                              return 'Informe a OP interna.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: nfController,
                          decoration: const InputDecoration(
                            labelText: 'Nota fiscal',
                            border: OutlineInputBorder(),
                          ),
                          validator: (valor) {
                            if (valor == null || valor.trim().isEmpty) {
                              return 'Informe a nota fiscal.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: volumesController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Quantidade de volumes',
                            border: OutlineInputBorder(),
                          ),
                          validator: (valor) {
                            final quantidade = int.tryParse(valor ?? '');
                            if (quantidade == null || quantidade <= 0) {
                              return 'Informe uma quantidade válida.';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pedAmarelo,
                    foregroundColor: pedGrafite,
                  ),
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;

                    Navigator.pop(
                      dialogContext,
                      PedidoDemo(
                        cliente: clienteSelecionado,
                        op: opController.text.trim(),
                        notaFiscal: nfController.text.trim(),
                        volumes: int.parse(volumesController.text),
                        status: 'PENDENTE',
                        data: DateTime.now(),
                      ),
                    );
                  },
                  child: const Text('Salvar pedido'),
                ),
              ],
            );
          },
        );
      },
    );

    if (novoPedido != null && mounted) {
  final agora = DateTime.now();
  final alteracoes = <HistoricoPedido>[];

  void registrarAlteracao(
    String campo,
    String valorAnterior,
    String valorNovo,
  ) {
    if (valorAnterior != valorNovo) {
      alteracoes.add(
        HistoricoPedido(
          campo: campo,
          valorAnterior: valorAnterior,
          valorNovo: valorNovo,
          nomeResponsavel: 'Usuário de demonstração',
          usuarioResponsavel: 'usuario.demo',
          dataHora: agora,
        ),
      );
    }
  }

  if (pedido != null) {
    registrarAlteracao('Cliente', pedido.cliente, novoPedido.cliente);
    registrarAlteracao('OP interna', pedido.op, novoPedido.op);
    registrarAlteracao(
      'Nota fiscal',
      pedido.notaFiscal,
      novoPedido.notaFiscal,
    );
    registrarAlteracao(
      'Quantidade de volumes',
      pedido.volumes.toString(),
      novoPedido.volumes.toString(),
    );
  }

  setState(() {
    if (pedido == null) {
    novoPedido.historico.add(
      HistoricoPedido(
        campo: 'Pedido criado',
        valorAnterior: '—',
        valorNovo: 'Pedido cadastrado',
        nomeResponsavel: 'Usuário de demonstração',
        usuarioResponsavel: 'usuario.demo',
        dataHora: agora,
      ),
    );

    pedidos.insert(0, novoPedido);
    } else {
      pedido.cliente = novoPedido.cliente;
      pedido.op = novoPedido.op;
      pedido.notaFiscal = novoPedido.notaFiscal;
      pedido.volumes = novoPedido.volumes;

      pedido.historico.addAll(alteracoes);
    }
  });

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        pedido == null
            ? 'Pedido cadastrado com sucesso.'
            : 'Pedido atualizado com sucesso.',
      ),
    ),
  );

    }
  }


void alterarStatus(PedidoDemo pedido, String novoStatus) {
  if (pedido.status == novoStatus) return;

  final statusAnterior = pedido.status;
  final agora = DateTime.now();

  setState(() {
    pedido.status = novoStatus;

    pedido.historico.add(
      HistoricoPedido(
        campo: 'Status',
        valorAnterior: statusAnterior,
        valorNovo: novoStatus,
        nomeResponsavel: 'Usuário de demonstração',
        usuarioResponsavel: 'usuario.demo',
        dataHora: agora,
      ),
    );
  });

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        'Status atualizado para $novoStatus.',
      ),
    ),
  );
}


  void abrirDetalhes(PedidoDemo pedido) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Detalhes do pedido'),
        content: SizedBox(
          width: 450,
          height: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cliente: ${pedido.cliente}'),
                const SizedBox(height: 12),
                Text('OP interna: ${pedido.op}'),
                const SizedBox(height: 12),
                Text('Nota fiscal: ${pedido.notaFiscal}'),
                const SizedBox(height: 12),
                Text('Quantidade de volumes: ${pedido.volumes}'),
                const SizedBox(height: 12),
                Text('Data: ${formatarData(pedido.data)}'),
                const SizedBox(height: 12),
                                
                const SizedBox(height: 8),
                const Text(
                  'Atualizar status:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  initialValue: pedido.status,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'PENDENTE',
                      child: Text('Pendente'),
                    ),
                    DropdownMenuItem(
                      value: 'EM SEPARAÇÃO',
                      child: Text('Em separação'),
                    ),
                    DropdownMenuItem(
                      value: 'PRONTO PARA EXPEDIÇÃO',
                      child: Text('Pronto para expedição'),
                    ),
                    DropdownMenuItem(
                      value: 'ENTREGUE',
                      child: Text('Entregue'),
                    ),
                  ],
                  onChanged: (novoStatus) {
                    if (novoStatus != null) {
                      alterarStatus(pedido, novoStatus);
                    }
                  },
                ),


                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 12),

                const Text(
                  'Histórico de alterações',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                if (pedido.historico.isEmpty)
                  const Text(
                    'Nenhuma alteração registrada até o momento.',
                    style: TextStyle(color: Colors.grey),
                  )
                else
                  ...pedido.historico.reversed.map((registro) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              registro.campo,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('De: ${registro.valorAnterior}'),
                            Text('Para: ${registro.valorNovo}'),
                            const SizedBox(height: 8),
                            Text(
                              'Responsável: ${registro.nomeResponsavel}',
                            ),
                            Text(
                              'Login: ${registro.usuarioResponsavel}',
                            ),
                            Text(
                              'Data e hora: ${registro.dataHora.day.toString().padLeft(2, '0')}/'
                              '${registro.dataHora.month.toString().padLeft(2, '0')}/'
                              '${registro.dataHora.year} às '
                              '${registro.dataHora.hour.toString().padLeft(2, '0')}:'
                              '${registro.dataHora.minute.toString().padLeft(2, '0')}:'
                              '${registro.dataHora.second.toString().padLeft(2, '0')}',
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: pedAmarelo,
              foregroundColor: pedGrafite,
            ),
            onPressed: () {
              Navigator.pop(context);
              abrirFormulario(pedido: pedido);
            },
            child: const Text('Editar pedido'),
          ),
        ],
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    final pendentes =
        pedidos.where((p) => p.status == 'PENDENTE').length;
    final separacao =
        pedidos.where((p) => p.status == 'EM SEPARAÇÃO').length;
    final entregues =
        pedidos.where((p) => p.status == 'ENTREGUE').length;

    return Scaffold(
      backgroundColor: pedFundo,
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
                      color: pedGrafite,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pedidos',
                          style: TextStyle(
                            color: pedGrafite,
                            fontSize: 29,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Cadastre e acompanhe os pedidos de expedição.',
                          style: TextStyle(color: pedCinza),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => abrirFormulario(),
                    icon: const Icon(Icons.add),
                    label: const Text('Novo pedido'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: pedAmarelo,
                      foregroundColor: pedGrafite,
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
                    'Total de pedidos',
                    pedidos.length.toString(),
                    Icons.receipt_long_outlined,
                  ),
                  _indicador(
                    'Pendentes',
                    pendentes.toString(),
                    Icons.pending_actions,
                  ),
                  _indicador(
                    'Em separação',
                    separacao.toString(),
                    Icons.inventory_2_outlined,
                  ),
                  _indicador(
                    'Entregues',
                    entregues.toString(),
                    Icons.check_circle_outline,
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
                        hintText: 'Pesquisar por cliente, OP ou nota fiscal...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: pedBranco,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 230,
                    child: DropdownButtonFormField<String>(
                      initialValue: filtroStatus,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: pedBranco,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'TODOS',
                          child: Text('Todos os status'),
                        ),
                        DropdownMenuItem(
                          value: 'PENDENTE',
                          child: Text('Pendente'),
                        ),
                        DropdownMenuItem(
                          value: 'EM SEPARAÇÃO',
                          child: Text('Em separação'),
                        ),
                        DropdownMenuItem(
                          value: 'PRONTO PARA EXPEDIÇÃO',
                          child: Text('Pronto para expedição'),
                        ),
                        DropdownMenuItem(
                          value: 'ENTREGUE',
                          child: Text('Entregue'),
                        ),
                      ],
                      onChanged: (valor) {
                        setState(() {
                          filtroStatus = valor ?? 'TODOS';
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
                    color: pedBranco,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: pedidosFiltrados.isEmpty
                      ? const Center(
                          child: Text('Nenhum pedido encontrado.'),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: pedidosFiltrados.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 20),
                          itemBuilder: (context, index) {
                            final pedido = pedidosFiltrados[index];
                            final cor = corStatus(pedido.status);

                            return ListTile(
                              onTap: () => abrirDetalhes(pedido),
                              leading: CircleAvatar(
                                backgroundColor: pedAmarelo.withValues(
                                  alpha: 0.25,
                                ),
                                child: const Icon(
                                  Icons.receipt_long,
                                  color: pedGrafite,
                                ),
                              ),
                              title: Text(
                                pedido.cliente,
                                style: const TextStyle(
                                  color: pedGrafite,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  'OP: ${pedido.op}  •  NF: ${pedido.notaFiscal}\n'
                                  'Volumes: ${pedido.volumes}  •  Data: ${formatarData(pedido.data)}',
                                  style: const TextStyle(
                                    color: pedCinza,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                              isThreeLine: true,
                              trailing: Chip(
                                label: Text(
                                  pedido.status,
                                  style: TextStyle(
                                    color: cor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                                backgroundColor: cor.withValues(alpha: 0.12),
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
                  color: pedCinza,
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
        color: pedBranco,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icone, color: pedGrafite, size: 27),
          const SizedBox(width: 13),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                valor,
                style: const TextStyle(
                  color: pedGrafite,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                titulo,
                style: const TextStyle(
                  color: pedCinza,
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
