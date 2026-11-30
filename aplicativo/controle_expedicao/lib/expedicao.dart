import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

const Color expAmarelo = Color(0xFFF4D119);
const Color expGrafite = Color(0xFF16161C);
const Color expBranco = Color(0xFFFEFEFE);
const Color expCinza = Color(0xFF777780);
const Color expFundo = Color(0xFFF3F3F5);
const Color expVerde = Color(0xFF26865C);
const Color expAzul = Color(0xFF3979B8);
const Color expLaranja = Color(0xFFD28B24);

class ExpedicaoPage extends StatefulWidget {
  const ExpedicaoPage({super.key});

  @override
  State<ExpedicaoPage> createState() => _ExpedicaoPageState();
}

class _ExpedicaoPageState extends State<ExpedicaoPage> {
  final TextEditingController _pesquisaController =
      TextEditingController();

  int pedidoSelecionado = 0;

  final List<Map<String, dynamic>> pedidos = [
    {
      'cliente': 'Cliente Industrial A',
      'op': 'OP2026001',
      'nf': 'NF10025',
      'volumes': 3,
      'lidos': 2,
      'status': 'EM CONFERÊNCIA',
      'data': 'Hoje, 09:30',
    },
    {
      'cliente': 'Metalúrgica São Paulo',
      'op': 'OP2026002',
      'nf': 'NF10026',
      'volumes': 5,
      'lidos': 0,
      'status': 'AGUARDANDO',
      'data': 'Hoje, 10:15',
    },
    {
      'cliente': 'Indústria Modelo',
      'op': 'OP2026003',
      'nf': 'NF10027',
      'volumes': 2,
      'lidos': 2,
      'status': 'CONCLUÍDO',
      'data': 'Hoje, 08:45',
    },
  ];

  List<Map<String, dynamic>> get pedidosFiltrados {
    final pesquisa = _pesquisaController.text.toLowerCase().trim();

    if (pesquisa.isEmpty) return pedidos;

    return pedidos.where((pedido) {
      return pedido['cliente'].toString().toLowerCase().contains(pesquisa) ||
          pedido['op'].toString().toLowerCase().contains(pesquisa) ||
          pedido['nf'].toString().toLowerCase().contains(pesquisa);
    }).toList();
  }

  Map<String, dynamic> get pedidoAtual => pedidos[pedidoSelecionado];

  @override
  void dispose() {
    _pesquisaController.dispose();
    super.dispose();
  }

  void _selecionarPedido(Map<String, dynamic> pedido) {
    setState(() {
      pedidoSelecionado = pedidos.indexOf(pedido);
    });
  }

  Future<void> _iniciarLeitura() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => const LeitorQrCodePage(),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: expFundo,
      appBar: AppBar(
        backgroundColor: expBranco,
        foregroundColor: expGrafite,
        elevation: 0,
        title: const Text(
          'Expedição',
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
          final bool desktop = constraints.maxWidth >= 950;

          return SingleChildScrollView(
            padding: EdgeInsets.all(desktop ? 25 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _cabecalho(),
                const SizedBox(height: 22),
                _indicadores(desktop),
                const SizedBox(height: 25),
                if (desktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _painelPedidos(),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 6,
                        child: _painelConferencia(),
                      ),
                    ],
                  )
                else ...[
                  _painelPedidos(),
                  const SizedBox(height: 18),
                  _painelConferencia(),
                ],
                const SizedBox(height: 20),
                const Center(
                  child: Text(
                    'DADOS FICTÍCIOS — VERSÃO DE DEMONSTRAÇÃO',
                    style: TextStyle(
                      color: expCinza,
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
    );
  }

  Widget _cabecalho() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Conferência de volumes',
          style: TextStyle(
            color: expGrafite,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Localize um pedido e confira todos os volumes antes da expedição.',
          style: TextStyle(
            color: expCinza,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _indicadores(bool desktop) {
    final aguardando =
        pedidos.where((p) => p['status'] == 'AGUARDANDO').length;
    final emConferencia =
        pedidos.where((p) => p['status'] == 'EM CONFERÊNCIA').length;
    final concluidos =
        pedidos.where((p) => p['status'] == 'CONCLUÍDO').length;

    final cards = [
      _cardIndicador(
        'Aguardando',
        aguardando.toString(),
        Icons.pending_actions_outlined,
        expLaranja,
      ),
      _cardIndicador(
        'Em conferência',
        emConferencia.toString(),
        Icons.qr_code_scanner,
        expAzul,
      ),
      _cardIndicador(
        'Concluídos',
        concluidos.toString(),
        Icons.check_circle_outline,
        expVerde,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final largura = constraints.maxWidth;
        final colunas = largura >= 700 ? 3 : 1;

        return GridView.count(
          crossAxisCount: colunas,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: colunas == 1 ? 4.0 : 2.2,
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: expBranco,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE7E7EA)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icone, color: cor, size: 23),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: expCinza,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  valor,
                  style: const TextStyle(
                    color: expGrafite,
                    fontSize: 23,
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

  Widget _painelPedidos() {
    return _painel(
      titulo: 'Pedidos',
      subtitulo: 'Pesquise e selecione um pedido para conferir.',
      child: Column(
        children: [
          TextField(
            controller: _pesquisaController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Cliente, OP ou nota fiscal',
              hintStyle: const TextStyle(
                color: expCinza,
                fontSize: 12,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: expCinza,
                size: 21,
              ),
              filled: true,
              fillColor: expFundo,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (pedidosFiltrados.isEmpty)
            const Padding(
              padding: EdgeInsets.all(25),
              child: Text(
                'Nenhum pedido encontrado.',
                style: TextStyle(color: expCinza, fontSize: 12),
              ),
            )
          else
            ...pedidosFiltrados.map((pedido) {
              final selecionado = pedido == pedidoAtual;

              return _itemPedido(pedido, selecionado);
            }),
        ],
      ),
    );
  }

  Widget _itemPedido(
    Map<String, dynamic> pedido,
    bool selecionado,
  ) {
    final int volumes = pedido['volumes'];
    final int lidos = pedido['lidos'];
    final double progresso = volumes == 0 ? 0 : lidos / volumes;

    return InkWell(
      onTap: () => _selecionarPedido(pedido),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selecionado
              ? expAmarelo.withValues(alpha: 0.13)
              : expBranco,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selecionado
                ? expAmarelo
                : const Color(0xFFE7E7EA),
            width: selecionado ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    pedido['cliente'],
                    style: const TextStyle(
                      color: expGrafite,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                _status(pedido['status']),
              ],
            ),
            const SizedBox(height: 9),
            Wrap(
              spacing: 14,
              runSpacing: 5,
              children: [
                _textoPequeno('OP: ${pedido['op']}'),
                _textoPequeno('NF: ${pedido['nf']}'),
              ],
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
                          const AlwaysStoppedAnimation<Color>(expVerde),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '$lidos/$volumes volumes',
                  style: const TextStyle(
                    color: expCinza,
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

  Widget _painelConferencia() {
    final pedido = pedidoAtual;
    final int volumes = pedido['volumes'];
    final int lidos = pedido['lidos'];
    final bool concluido = lidos >= volumes;

    return _painel(
      titulo: 'Conferência do pedido',
      subtitulo: 'Detalhes e situação dos volumes selecionados.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: expFundo,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pedido['cliente'],
                  style: const TextStyle(
                    color: expGrafite,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _dadoPedido('ORDEM DE PRODUÇÃO', pedido['op']),
                    ),
                    Expanded(
                      child: _dadoPedido('NOTA FISCAL', pedido['nf']),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: _dadoPedido(
                        'VOLUMES ESPERADOS',
                        volumes.toString(),
                      ),
                    ),
                    Expanded(
                      child: _dadoPedido(
                        'VOLUMES CONFERIDOS',
                        lidos.toString(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _areaLeitura(),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Volumes do pedido',
                  style: TextStyle(
                    color: expGrafite,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '$lidos de $volumes',
                style: const TextStyle(
                  color: expCinza,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(volumes, (index) {
            final bool lido = index < lidos;

            return _itemVolume(index + 1, volumes, lido);
          }),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: concluido
                  ? expVerde.withValues(alpha: 0.10)
                  : expLaranja.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: concluido
                    ? expVerde.withValues(alpha: 0.35)
                    : expLaranja.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  concluido
                      ? Icons.check_circle
                      : Icons.info_outline,
                  color: concluido ? expVerde : expLaranja,
                  size: 21,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    concluido
                        ? 'Todos os volumes foram conferidos.'
                        : 'Ainda existem ${volumes - lidos} volume(s) pendente(s).',
                    style: TextStyle(
                      color: concluido ? expVerde : expLaranja,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _areaLeitura() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: expGrafite,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.qr_code_scanner_rounded,
            color: expAmarelo,
            size: 38,
          ),
          const SizedBox(height: 10),
          const Text(
            'Leitura de QR Code',
            style: TextStyle(
              color: expBranco,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Aponte a câmera do celular para a etiqueta do volume.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFB8B8C0),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _iniciarLeitura,
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Iniciar leitura'),
              style: ElevatedButton.styleFrom(
                backgroundColor: expAmarelo,
                foregroundColor: expGrafite,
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
        ],
      ),
    );
  }

  Widget _itemVolume(int numero, int total, bool lido) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        color: expBranco,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFE7E7EA)),
      ),
      child: Row(
        children: [
          Icon(
            lido ? Icons.check_circle : Icons.radio_button_unchecked,
            color: lido ? expVerde : expCinza,
            size: 21,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Volume $numero/$total',
                  style: const TextStyle(
                    color: expGrafite,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  lido ? 'Conferido' : 'Aguardando leitura',
                  style: const TextStyle(
                    color: expCinza,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Text(
            lido ? 'LIDO' : 'PENDENTE',
            style: TextStyle(
              color: lido ? expVerde : expLaranja,
              fontSize: 9,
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
        color: expBranco,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE7E7EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: expGrafite,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitulo,
            style: const TextStyle(
              color: expCinza,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 17),
          child,
        ],
      ),
    );
  }

  Widget _dadoPedido(String titulo, String valor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            color: expCinza,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          valor,
          style: const TextStyle(
            color: expGrafite,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _textoPequeno(String texto) {
    return Text(
      texto,
      style: const TextStyle(
        color: expCinza,
        fontSize: 10,
      ),
    );
  }

  Widget _status(String status) {
    Color cor;

    switch (status) {
      case 'CONCLUÍDO':
        cor = expVerde;
        break;
      case 'EM CONFERÊNCIA':
        cor = expAzul;
        break;
      default:
        cor = expLaranja;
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



class LeitorQrCodePage extends StatefulWidget {
  const LeitorQrCodePage({super.key});

  @override
  State<LeitorQrCodePage> createState() => _LeitorQrCodePageState();
}

class _LeitorQrCodePageState extends State<LeitorQrCodePage> {
  late final MobileScannerController _controller;

  bool _cameraPausada = false;
  String? _ultimoCodigo;

  @override
  void initState() {
    super.initState();

    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
  }

  void _aoDetectar(BarcodeCapture captura) {
    for (final codigo in captura.barcodes) {
      final valor = codigo.rawValue?.trim();

      if (valor != null && valor.isNotEmpty) {
        if (!mounted) return;

        setState(() {
          _ultimoCodigo = valor;
        });

        return;
      }
    }
  }

  Future<void> _alternarCamera() async {
    if (_cameraPausada) {
      await _controller.start();

      if (mounted) {
        setState(() {
          _cameraPausada = false;
        });
      }
    } else {
      await _controller.stop();

      if (mounted) {
        setState(() {
          _cameraPausada = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: expGrafite,
        foregroundColor: expBranco,
        title: const Text(
          'Leitura contínua',
          style: TextStyle(fontSize: 17),
        ),
        actions: [
          IconButton(
            onPressed: () => _controller.toggleTorch(),
            icon: const Icon(Icons.flash_on),
            tooltip: 'Lanterna',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: _aoDetectar,
                  errorBuilder: (context, error) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(25),
                        child: Text(
                          'Não foi possível acessar a câmera.\n\n'
                          'Verifique a permissão nas configurações do Android.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    );
                  },
                ),

                IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: expAmarelo,
                          width: 4,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),

                if (_cameraPausada)
                  Container(
                    color: Colors.black54,
                    child: const Center(
                      child: Text(
                        'CÂMERA PAUSADA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                Positioned(
                  top: 20,
                  left: 20,
                  right: 20,
                  child: Text(
                    'Aponte para o QR Code da etiqueta',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          color: Colors.black,
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            color: expGrafite,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.qr_code_scanner,
                      color: expAmarelo,
                    ),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Text(
                        'Última leitura',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (_ultimoCodigo != null)
                      const Icon(
                        Icons.check_circle,
                        color: Colors.greenAccent,
                      ),
                  ],
                ),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    _ultimoCodigo ?? 'Aguardando leitura...',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _alternarCamera,
                        icon: Icon(
                          _cameraPausada
                              ? Icons.play_arrow
                              : Icons.pause,
                        ),
                        label: Text(
                          _cameraPausada ? 'Retomar' : 'Pausar',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: expAmarelo,
                          foregroundColor: expGrafite,
                          padding: const EdgeInsets.symmetric(
                            vertical: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.close),
                        label: const Text('Encerrar'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(
                            color: Colors.white54,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
