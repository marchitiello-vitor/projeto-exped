
import 'package:flutter/material.dart';

const Color terAmarelo = Color(0xFFF4D119);
const Color terGrafite = Color(0xFF16161C);
const Color terBranco = Color(0xFFFEFEFE);
const Color terCinza = Color(0xFF777780);
const Color terFundo = Color(0xFFF3F3F5);
const Color terVerde = Color(0xFF26865C);
const Color terAzul = Color(0xFF3979B8);
const Color terLaranja = Color(0xFFD28B24);
const Color terRoxo = Color(0xFF8A6BB5);

class TerceirizacaoPage extends StatefulWidget {
  const TerceirizacaoPage({super.key});

  @override
  State<TerceirizacaoPage> createState() => _TerceirizacaoPageState();
}

class _TerceirizacaoPageState extends State<TerceirizacaoPage> {
  final TextEditingController _pesquisaController =
      TextEditingController();

  int remessaSelecionada = 0;

  final List<Map<String, dynamic>> remessas = [
    {
      'codigo': 'REM-0001',
      'fornecedor': 'Galvanização Industrial',
      'servico': 'Galvanização a fogo',
      'material': 'Suporte metálico',
      'quantidade': 150,
      'retornado': 100,
      'envio': '20/11/2026',
      'previsao': '25/11/2026',
      'status': 'PARCIAL',
    },
    {
      'codigo': 'REM-0002',
      'fornecedor': 'Pintura Especializada',
      'servico': 'Pintura eletrostática',
      'material': 'Caixa metálica',
      'quantidade': 80,
      'retornado': 0,
      'envio': '21/11/2026',
      'previsao': '27/11/2026',
      'status': 'ENVIADA',
    },
    {
      'codigo': 'REM-0003',
      'fornecedor': 'Usinagem Central',
      'servico': 'Usinagem',
      'material': 'Eixo industrial',
      'quantidade': 50,
      'retornado': 50,
      'envio': '18/11/2026',
      'previsao': '22/11/2026',
      'status': 'CONCLUÍDA',
    },
    {
      'codigo': 'REM-0004',
      'fornecedor': 'Tratamento de Superfície',
      'servico': 'Tratamento térmico',
      'material': 'Pino de fixação',
      'quantidade': 200,
      'retornado': 0,
      'envio': '22/11/2026',
      'previsao': '29/11/2026',
      'status': 'ENVIADA',
    },
  ];

  List<Map<String, dynamic>> get remessasFiltradas {
    final pesquisa = _pesquisaController.text.toLowerCase().trim();

    if (pesquisa.isEmpty) return remessas;

    return remessas.where((remessa) {
      return remessa['codigo'].toString().toLowerCase().contains(pesquisa) ||
          remessa['fornecedor']
              .toString()
              .toLowerCase()
              .contains(pesquisa) ||
          remessa['material']
              .toString()
              .toLowerCase()
              .contains(pesquisa) ||
          remessa['servico']
              .toString()
              .toLowerCase()
              .contains(pesquisa);
    }).toList();
  }

  Map<String, dynamic> get remessaAtual => remessas[remessaSelecionada];

  @override
  void dispose() {
    _pesquisaController.dispose();
    super.dispose();
  }

  void _selecionarRemessa(Map<String, dynamic> remessa) {
    setState(() {
      remessaSelecionada = remessas.indexOf(remessa);
    });
  }

  void _registrarRetorno() {
    final remessa = remessaAtual;
    final pendente =
        (remessa['quantidade'] as int) - (remessa['retornado'] as int);

    if (pendente <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Esta remessa já foi totalmente recebida.'),
        ),
      );
      return;
    }

    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Registrar retorno'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Quantidade pendente: $pendente'),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantidade recebida',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final quantidade = int.tryParse(controller.text);

                if (quantidade == null ||
                    quantidade <= 0 ||
                    quantidade > pendente) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Informe uma quantidade entre 1 e $pendente.',
                      ),
                    ),
                  );
                  return;
                }

                setState(() {
                  remessa['retornado'] =
                      (remessa['retornado'] as int) + quantidade;

                  remessa['status'] =
                      remessa['retornado'] == remessa['quantidade']
                          ? 'CONCLUÍDA'
                          : 'PARCIAL';
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Retorno registrado na demonstração.'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: terAmarelo,
                foregroundColor: terGrafite,
              ),
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    ).then((_) => controller.dispose());
  }

  void _novaRemessa() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'O cadastro de novas remessas será conectado ao backend na próxima etapa.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: terFundo,
      appBar: AppBar(
        backgroundColor: terBranco,
        foregroundColor: terGrafite,
        elevation: 0,
        title: const Text(
          'Terceirização',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE7E7EA)),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final desktop = constraints.maxWidth >= 950;

          return SingleChildScrollView(
            padding: EdgeInsets.all(desktop ? 25 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _cabecalho(),
                const SizedBox(height: 22),
                _indicadores(),
                const SizedBox(height: 25),
                if (desktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _painelRemessas(),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 6,
                        child: _painelDetalhes(),
                      ),
                    ],
                  )
                else ...[
                  _painelRemessas(),
                  const SizedBox(height: 18),
                  _painelDetalhes(),
                ],
                const SizedBox(height: 20),
                const Center(
                  child: Text(
                    'DADOS FICTÍCIOS — VERSÃO DE DEMONSTRAÇÃO',
                    style: TextStyle(
                      color: terCinza,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _novaRemessa,
        backgroundColor: terAmarelo,
        foregroundColor: terGrafite,
        icon: const Icon(Icons.add),
        label: const Text(
          'Nova remessa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _cabecalho() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Controle de terceirização',
          style: TextStyle(
            color: terGrafite,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Acompanhe materiais enviados, serviços externos e retornos.',
          style: TextStyle(
            color: terCinza,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _indicadores() {
    final enviadas =
        remessas.where((r) => r['status'] == 'ENVIADA').length;
    final parciais =
        remessas.where((r) => r['status'] == 'PARCIAL').length;
    final concluidas =
        remessas.where((r) => r['status'] == 'CONCLUÍDA').length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final colunas = constraints.maxWidth >= 700 ? 4 : 2;

        final cards = [
          _cardIndicador(
            'Total de remessas',
            remessas.length.toString(),
            Icons.inventory_2_outlined,
            terAzul,
          ),
          _cardIndicador(
            'Enviadas',
            enviadas.toString(),
            Icons.local_shipping_outlined,
            terLaranja,
          ),
          _cardIndicador(
            'Retorno parcial',
            parciais.toString(),
            Icons.pending_actions_outlined,
            terRoxo,
          ),
          _cardIndicador(
            'Concluídas',
            concluidas.toString(),
            Icons.check_circle_outline,
            terVerde,
          ),
        ];

        return GridView.count(
          crossAxisCount: colunas,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: colunas == 2 ? 2.0 : 1.8,
          children: cards,
        );
      },
    );
  }

  Widget _cardIndicador(
    String titulo,
    String valor,
    IconData icone,
    Color cor,
  ) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: terBranco,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE7E7EA)),
      ),
      child: Row(
        children: [
          Icon(icone, color: cor, size: 23),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: terCinza,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  valor,
                  style: const TextStyle(
                    color: terGrafite,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _painelRemessas() {
    return _painel(
      titulo: 'Remessas',
      subtitulo: 'Pesquise e selecione uma remessa.',
      child: Column(
        children: [
          TextField(
            controller: _pesquisaController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Código, fornecedor ou material',
              hintStyle: const TextStyle(
                color: terCinza,
                fontSize: 11,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: terCinza,
                size: 21,
              ),
              filled: true,
              fillColor: terFundo,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (remessasFiltradas.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Nenhuma remessa encontrada.',
                style: TextStyle(color: terCinza, fontSize: 12),
              ),
            )
          else
            ...remessasFiltradas.map((remessa) {
              return _itemRemessa(
                remessa,
                remessa == remessaAtual,
              );
            }),
        ],
      ),
    );
  }

  Widget _itemRemessa(
    Map<String, dynamic> remessa,
    bool selecionada,
  ) {
    final int quantidade = remessa['quantidade'];
    final int retornado = remessa['retornado'];
    final progresso = retornado / quantidade;

    return InkWell(
      onTap: () => _selecionarRemessa(remessa),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selecionada
              ? terAmarelo.withValues(alpha: 0.13)
              : terBranco,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selecionada
                ? terAmarelo
                : const Color(0xFFE7E7EA),
            width: selecionada ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    remessa['codigo'],
                    style: const TextStyle(
                      color: terGrafite,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _status(remessa['status']),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              remessa['fornecedor'],
              style: const TextStyle(
                color: terGrafite,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              remessa['servico'],
              style: const TextStyle(
                color: terCinza,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: progresso,
                      minHeight: 7,
                      backgroundColor: const Color(0xFFE7E7EA),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(terVerde),
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Text(
                  '$retornado/$quantidade',
                  style: const TextStyle(
                    color: terCinza,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _painelDetalhes() {
    final remessa = remessaAtual;
    final int quantidade = remessa['quantidade'];
    final int retornado = remessa['retornado'];
    final int pendente = quantidade - retornado;

    return _painel(
      titulo: 'Detalhes da remessa',
      subtitulo: 'Informações do envio e acompanhamento do retorno.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: terFundo,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        remessa['codigo'],
                        style: const TextStyle(
                          color: terGrafite,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _status(remessa['status']),
                  ],
                ),
                const SizedBox(height: 14),
                _dado('FORNECEDOR', remessa['fornecedor']),
                const SizedBox(height: 12),
                _dado('SERVIÇO CONTRATADO', remessa['servico']),
                const SizedBox(height: 12),
                _dado('MATERIAL', remessa['material']),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _dado('DATA DE ENVIO', remessa['envio']),
                    ),
                    Expanded(
                      child: _dado('PREVISÃO DE RETORNO', remessa['previsao']),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Controle de quantidades',
            style: TextStyle(
              color: terGrafite,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _quantidadeCard(
                  'Enviado',
                  quantidade,
                  terAzul,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _quantidadeCard(
                  'Retornado',
                  retornado,
                  terVerde,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _quantidadeCard(
                  'Pendente',
                  pendente,
                  terLaranja,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: quantidade == 0 ? 0 : retornado / quantidade,
              minHeight: 10,
              backgroundColor: const Color(0xFFE7E7EA),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(terVerde),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(retornado / quantidade * 100).toStringAsFixed(0)}% recebido',
            style: const TextStyle(
              color: terCinza,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: pendente > 0 ? _registrarRetorno : null,
              icon: const Icon(Icons.assignment_return_outlined),
              label: const Text('Registrar retorno'),
              style: ElevatedButton.styleFrom(
                backgroundColor: terAmarelo,
                foregroundColor: terGrafite,
                disabledBackgroundColor: const Color(0xFFE7E7EA),
                disabledForegroundColor: terCinza,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'O registro definitivo dos envios e retornos será armazenado no sistema após a integração com o backend.',
            style: TextStyle(
              color: terCinza,
              fontSize: 10,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _quantidadeCard(
    String titulo,
    int valor,
    Color cor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: terCinza,
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            valor.toString(),
            style: TextStyle(
              color: cor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _painel({
    required String titulo,
    required String subtitulo,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: terBranco,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE7E7EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: terGrafite,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitulo,
            style: const TextStyle(
              color: terCinza,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 17),
          child,
        ],
      ),
    );
  }

  Widget _dado(String titulo, String valor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            color: terCinza,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          valor,
          style: const TextStyle(
            color: terGrafite,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _status(String status) {
    Color cor;

    switch (status) {
      case 'CONCLUÍDA':
        cor = terVerde;
        break;
      case 'PARCIAL':
        cor = terRoxo;
        break;
      default:
        cor = terLaranja;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: cor,
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
