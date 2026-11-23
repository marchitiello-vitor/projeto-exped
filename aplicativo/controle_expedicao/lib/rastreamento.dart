
import 'package:flutter/material.dart';

const Color rasAmarelo = Color(0xFFF4D119);
const Color rasGrafite = Color(0xFF16161C);
const Color rasBranco = Color(0xFFFEFEFE);
const Color rasCinza = Color(0xFF777780);
const Color rasFundo = Color(0xFFF3F3F5);
const Color rasVerde = Color(0xFF26865C);
const Color rasAzul = Color(0xFF3979B8);
const Color rasLaranja = Color(0xFFD28B24);
const Color rasVermelho = Color(0xFFC34B4B);

class RastreamentoPage extends StatefulWidget {
  const RastreamentoPage({super.key});

  @override
  State<RastreamentoPage> createState() => _RastreamentoPageState();
}

class _RastreamentoPageState extends State<RastreamentoPage> {
  final TextEditingController _pesquisaController =
      TextEditingController();

  int veiculoSelecionado = 0;
  String filtroSelecionado = 'Todos';

  final List<Map<String, dynamic>> veiculos = [
    {
      'placa': 'ABC1D23',
      'modelo': 'Caminhão Volkswagen',
      'motorista': 'Carlos Oliveira',
      'status': 'EM ROTA',
      'localizacao': 'São Paulo - SP',
      'destino': 'Campinas - SP',
      'atualizacao': 'Hoje, 10:35',
      'velocidade': '65 km/h',
      'latitude': '-23.5505',
      'longitude': '-46.6333',
      'historico': [
        {
          'local': 'São Paulo - SP',
          'horario': '10:35',
          'evento': 'Posição atual',
        },
        {
          'local': 'Jundiaí - SP',
          'horario': '09:50',
          'evento': 'Passagem registrada',
        },
        {
          'local': 'São Paulo - SP',
          'horario': '08:15',
          'evento': 'Saída da empresa',
        },
      ],
    },
    {
      'placa': 'DEF4G56',
      'modelo': 'Mercedes-Benz Accelo',
      'motorista': 'Roberto Santos',
      'status': 'PARADO',
      'localizacao': 'Jundiaí - SP',
      'destino': 'Sorocaba - SP',
      'atualizacao': 'Hoje, 10:20',
      'velocidade': '0 km/h',
      'latitude': '-23.1857',
      'longitude': '-46.8978',
      'historico': [
        {
          'local': 'Jundiaí - SP',
          'horario': '10:20',
          'evento': 'Veículo parado',
        },
        {
          'local': 'Jundiaí - SP',
          'horario': '09:10',
          'evento': 'Chegada à região',
        },
      ],
    },
    {
      'placa': 'GHI7J89',
      'modelo': 'Iveco Daily',
      'motorista': 'Marcos Ferreira',
      'status': 'DISPONÍVEL',
      'localizacao': 'Empresa - SP',
      'destino': 'Sem destino definido',
      'atualizacao': 'Hoje, 10:00',
      'velocidade': '0 km/h',
      'latitude': '-23.5610',
      'longitude': '-46.6550',
      'historico': [
        {
          'local': 'Empresa - SP',
          'horario': '10:00',
          'evento': 'Veículo disponível',
        },
        {
          'local': 'Empresa - SP',
          'horario': '07:30',
          'evento': 'Entrada na empresa',
        },
      ],
    },
    {
      'placa': 'JKL2M34',
      'modelo': 'Ford Cargo',
      'motorista': 'André Martins',
      'status': 'SEM SINAL',
      'localizacao': 'Última posição conhecida: Campinas - SP',
      'destino': 'Ribeirão Preto - SP',
      'atualizacao': 'Hoje, 08:45',
      'velocidade': 'Indisponível',
      'latitude': '-22.9056',
      'longitude': '-47.0608',
      'historico': [
        {
          'local': 'Campinas - SP',
          'horario': '08:45',
          'evento': 'Última posição recebida',
        },
        {
          'local': 'Jundiaí - SP',
          'horario': '07:50',
          'evento': 'Passagem registrada',
        },
      ],
    },
  ];

  Map<String, dynamic> get veiculoAtual =>
      veiculos[veiculoSelecionado];

  List<Map<String, dynamic>> get veiculosFiltrados {
    final pesquisa = _pesquisaController.text.toLowerCase().trim();

    return veiculos.where((veiculo) {
      final correspondePesquisa = pesquisa.isEmpty ||
          veiculo['placa'].toString().toLowerCase().contains(pesquisa) ||
          veiculo['motorista']
              .toString()
              .toLowerCase()
              .contains(pesquisa) ||
          veiculo['modelo'].toString().toLowerCase().contains(pesquisa);

      final correspondeFiltro = filtroSelecionado == 'Todos' ||
          veiculo['status'] == filtroSelecionado;

      return correspondePesquisa && correspondeFiltro;
    }).toList();
  }

  @override
  void dispose() {
    _pesquisaController.dispose();
    super.dispose();
  }

  void _selecionarVeiculo(Map<String, dynamic> veiculo) {
    setState(() {
      veiculoSelecionado = veiculos.indexOf(veiculo);
    });
  }

  void _mostrarDetalhesHistorico(Map<String, dynamic> registro) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registro de localização'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Evento: ${registro['evento']}'),
            const SizedBox(height: 8),
            Text('Local: ${registro['local']}'),
            const SizedBox(height: 8),
            Text('Horário: ${registro['horario']}'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: rasFundo,
      appBar: AppBar(
        backgroundColor: rasBranco,
        foregroundColor: rasGrafite,
        elevation: 0,
        title: const Text(
          'Rastreamento',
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
                        child: _painelVeiculos(),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 6,
                        child: _painelDetalhes(),
                      ),
                    ],
                  )
                else ...[
                  _painelVeiculos(),
                  const SizedBox(height: 18),
                  _painelDetalhes(),
                ],
                const SizedBox(height: 20),
                const Center(
                  child: Text(
                    'DADOS FICTÍCIOS — VERSÃO DE DEMONSTRAÇÃO',
                    style: TextStyle(
                      color: rasCinza,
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
          'Acompanhamento da frota',
          style: TextStyle(
            color: rasGrafite,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Consulte a situação dos veículos e acompanhe suas últimas posições.',
          style: TextStyle(
            color: rasCinza,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _indicadores() {
    final emRota =
        veiculos.where((v) => v['status'] == 'EM ROTA').length;
    final parados =
        veiculos.where((v) => v['status'] == 'PARADO').length;
    final disponiveis =
        veiculos.where((v) => v['status'] == 'DISPONÍVEL').length;
    final semSinal =
        veiculos.where((v) => v['status'] == 'SEM SINAL').length;

    final cards = [
      _cardIndicador(
        'Veículos cadastrados',
        veiculos.length.toString(),
        Icons.local_shipping_outlined,
        rasAzul,
      ),
      _cardIndicador(
        'Em rota',
        emRota.toString(),
        Icons.route_outlined,
        rasVerde,
      ),
      _cardIndicador(
        'Parados / disponíveis',
        (parados + disponiveis).toString(),
        Icons.local_parking_outlined,
        rasLaranja,
      ),
      _cardIndicador(
        'Sem sinal',
        semSinal.toString(),
        Icons.signal_wifi_off,
        rasVermelho,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final colunas = constraints.maxWidth >= 700 ? 4 : 2;

        return GridView.count(
          crossAxisCount: colunas,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: colunas == 2 ? 1.9 : 1.7,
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
        color: rasBranco,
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
                    color: rasCinza,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  valor,
                  style: const TextStyle(
                    color: rasGrafite,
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

  Widget _painelVeiculos() {
    return _painel(
      titulo: 'Veículos',
      subtitulo: 'Pesquise e selecione um veículo.',
      child: Column(
        children: [
          TextField(
            controller: _pesquisaController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Placa, modelo ou motorista',
              hintStyle: const TextStyle(
                color: rasCinza,
                fontSize: 11,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: rasCinza,
                size: 21,
              ),
              filled: true,
              fillColor: rasFundo,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              'Todos',
              'EM ROTA',
              'PARADO',
              'DISPONÍVEL',
              'SEM SINAL',
            ].map((filtro) {
              final selecionado = filtroSelecionado == filtro;

              return ChoiceChip(
                label: Text(
                  filtro,
                  style: TextStyle(
                    color: rasGrafite,
                    fontSize: 9,
                    fontWeight: selecionado
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                selected: selecionado,
                selectedColor: rasAmarelo,
                backgroundColor: rasBranco,
                side: BorderSide(
                  color: selecionado
                      ? rasAmarelo
                      : const Color(0xFFE7E7EA),
                ),
                onSelected: (_) {
                  setState(() {
                    filtroSelecionado = filtro;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          if (veiculosFiltrados.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Nenhum veículo encontrado.',
                style: TextStyle(color: rasCinza, fontSize: 12),
              ),
            )
          else
            ...veiculosFiltrados.map((veiculo) {
              return _itemVeiculo(
                veiculo,
                veiculo == veiculoAtual,
              );
            }),
        ],
      ),
    );
  }

  Widget _itemVeiculo(
    Map<String, dynamic> veiculo,
    bool selecionado,
  ) {
    final cor = _corStatus(veiculo['status']);

    return InkWell(
      onTap: () => _selecionarVeiculo(veiculo),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selecionado
              ? rasAmarelo.withValues(alpha: 0.13)
              : rasBranco,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selecionado
                ? rasAmarelo
                : const Color(0xFFE7E7EA),
            width: selecionado ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                Icons.local_shipping_outlined,
                color: cor,
                size: 23,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    veiculo['placa'],
                    style: const TextStyle(
                      color: rasGrafite,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    veiculo['motorista'],
                    style: const TextStyle(
                      color: rasCinza,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    veiculo['localizacao'],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: rasCinza,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            _status(veiculo['status']),
          ],
        ),
      ),
    );
  }

  Widget _painelDetalhes() {
    final veiculo = veiculoAtual;
    final List<dynamic> historico = veiculo['historico'];

    return _painel(
      titulo: 'Detalhes do veículo',
      subtitulo: 'Informações da viagem e última posição conhecida.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: rasFundo,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        veiculo['placa'],
                        style: const TextStyle(
                          color: rasGrafite,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _status(veiculo['status']),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  veiculo['modelo'],
                  style: const TextStyle(
                    color: rasCinza,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 16),
                _dado('MOTORISTA', veiculo['motorista']),
                const SizedBox(height: 13),
                Row(
                  children: [
                    Expanded(
                      child: _dado('ORIGEM / POSIÇÃO', veiculo['localizacao']),
                    ),
                    Expanded(
                      child: _dado('DESTINO', veiculo['destino']),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    Expanded(
                      child: _dado('VELOCIDADE', veiculo['velocidade']),
                    ),
                    Expanded(
                      child: _dado(
                        'ÚLTIMA ATUALIZAÇÃO',
                        veiculo['atualizacao'],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _mapaDemonstrativo(veiculo),
          const SizedBox(height: 20),
          const Text(
            'Histórico de posições',
            style: TextStyle(
              color: rasGrafite,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...historico.map((registro) {
            return _itemHistorico(registro);
          }),
          const SizedBox(height: 12),
          const Text(
            'As posições, velocidades e horários exibidos são fictícios. O rastreamento real dependerá da integração com os celulares Android instalados nos veículos.',
            style: TextStyle(
              color: rasCinza,
              fontSize: 10,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapaDemonstrativo(Map<String, dynamic> veiculo) {
    return Container(
      height: 190,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E9E5),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFD9DED9)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _MapaDemonstrativoPainter(),
            ),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: rasBranco,
                shape: BoxShape.circle,
                border: Border.all(
                  color: rasAmarelo,
                  width: 4,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.local_shipping_rounded,
                color: rasGrafite,
                size: 25,
              ),
            ),
          ),
          Positioned(
            left: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: rasBranco,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                children: [
                  Icon(Icons.location_on, color: rasVerde, size: 15),
                  SizedBox(width: 4),
                  Text(
                    'Mapa demonstrativo',
                    style: TextStyle(
                      color: rasGrafite,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: rasBranco,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                '${veiculo['latitude']}, ${veiculo['longitude']}',
                style: const TextStyle(
                  color: rasGrafite,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemHistorico(Map<String, dynamic> registro) {
    return InkWell(
      onTap: () => _mostrarDetalhesHistorico(registro),
      borderRadius: BorderRadius.circular(9),
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: rasFundo,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              color: rasAzul,
              size: 21,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    registro['evento'],
                    style: const TextStyle(
                      color: rasGrafite,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    registro['local'],
                    style: const TextStyle(
                      color: rasCinza,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              registro['horario'],
              style: const TextStyle(
                color: rasCinza,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 5),
            const Icon(
              Icons.chevron_right,
              color: rasCinza,
              size: 17,
            ),
          ],
        ),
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
        color: rasBranco,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE7E7EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: rasGrafite,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitulo,
            style: const TextStyle(
              color: rasCinza,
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
            color: rasCinza,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          valor,
          style: const TextStyle(
            color: rasGrafite,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Color _corStatus(String status) {
    switch (status) {
      case 'EM ROTA':
        return rasVerde;
      case 'PARADO':
        return rasLaranja;
      case 'DISPONÍVEL':
        return rasAzul;
      default:
        return rasVermelho;
    }
  }

  Widget _status(String status) {
    final cor = _corStatus(status);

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

class _MapaDemonstrativoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()
      ..color = const Color(0xFFD1D9D1)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final ruas = [
      Path()
        ..moveTo(0, size.height * 0.25)
        ..lineTo(size.width, size.height * 0.55),
      Path()
        ..moveTo(0, size.height * 0.75)
        ..lineTo(size.width, size.height * 0.35),
      Path()
        ..moveTo(size.width * 0.25, 0)
        ..lineTo(size.width * 0.65, size.height),
      Path()
        ..moveTo(size.width * 0.80, 0)
        ..lineTo(size.width * 0.40, size.height),
    ];

    for (final rua in ruas) {
      canvas.drawPath(rua, tinta);
    }

    final rota = Paint()
      ..color = rasAzul
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final caminho = Path()
      ..moveTo(size.width * 0.12, size.height * 0.78)
      ..lineTo(size.width * 0.34, size.height * 0.62)
      ..lineTo(size.width * 0.53, size.height * 0.70)
      ..lineTo(size.width * 0.76, size.height * 0.25);

    canvas.drawPath(caminho, rota);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
