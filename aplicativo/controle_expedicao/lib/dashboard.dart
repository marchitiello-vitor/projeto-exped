import 'package:flutter/material.dart';
import 'funcionarios.dart';
import 'clientes.dart';
import 'pedidos.dart';
import 'expedicao.dart';
import 'terceirizacao.dart';
import 'rastreamento.dart';

const Color dashAmarelo = Color(0xFFF4D119);
const Color dashGrafite = Color(0xFF16161C);
const Color dashBranco = Color(0xFFFEFEFE);
const Color dashCinza = Color(0xFF777780);
const Color dashFundo = Color(0xFFF3F3F5);

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String periodoSelecionado = 'Semanal';
  final GlobalKey<ScaffoldState> _scaffoldKey =
    GlobalKey<ScaffoldState>();

  void _abrirFuncionarios() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FuncionariosPage(),
      ),
    );
  }

  void _abrirClientes() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const ClientesPage(
        perfilUsuario: 'ADMIN',
      ),
    ),
  );
}

  void _abrirPedidos() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const PedidosPage(),
    ),
  );
}

  void _abrirExpedicao() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const ExpedicaoPage(),
    ),
  );
}
  
  void _abrirTerceirizacao() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const TerceirizacaoPage(),
    ),
  );
}

  void _abrirRastreamento() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const RastreamentoPage(),
    ),
  );
}


  @override
    Widget build(BuildContext context) {
      return Scaffold(
        key: _scaffoldKey,
        backgroundColor: dashFundo,

        drawer: MediaQuery.of(context).size.width < 850
      ? Drawer(
          width: 235,
          child: SafeArea(
            child: _menuLateral(),
          ),
        )
      : null,


      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool desktop = constraints.maxWidth >= 850;

            return Row(
              children: [
                if (desktop) _menuLateral(),
                Expanded(
                  child: Column(
                    children: [
                      _cabecalho(desktop),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _tituloDashboard(),
                              const SizedBox(height: 22),
                              _filtros(),
                              const SizedBox(height: 22),
                              _indicadores(constraints.maxWidth),
                              const SizedBox(height: 28),
                              _tituloSecao(
                                'Movimentações',
                                'Resumo de atividades',
                              ),
                              const SizedBox(height: 15),
                              _grafico(),
                              const SizedBox(height: 28),
                              _tituloSecao(
                                'Atividades recentes',
                                'Últimas movimentações registradas',
                              ),
                              const SizedBox(height: 15),
                              _historico(),
                              const SizedBox(height: 25),
                              const Center(
                                child: Text(
                                  'DADOS FICTÍCIOS — VERSÃO DE DEMONSTRAÇÃO',
                                  style: TextStyle(
                                    color: dashCinza,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),  
    );
  }

  Widget _menuLateral() {
    return Container(
      width: 235,
      color: dashGrafite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 32, 18, 35),
            child: Row(
              children: [
                const Icon(
                  Icons.inventory_2_rounded,
                  color: dashAmarelo,
                  size: 30,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'CONTROLE DE\nEXPEDIÇÃO',
                    style: TextStyle(
                      color: dashBranco,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 22, bottom: 12),
            child: Text(
              'MENU PRINCIPAL',
              style: TextStyle(
                color: dashCinza,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          _itemMenu(Icons.dashboard_rounded, 'Dashboard', true),

          _itemMenu(Icons.local_shipping_outlined,
              'Expedição',
              false,
              onTap: _abrirExpedicao,),

          _itemMenu(Icons.factory_outlined,
              'Terceirização',
              false,
              onTap: _abrirTerceirizacao,),

          _itemMenu(
              Icons.location_on_outlined,
              'Rastreamento',
              false,
              onTap: _abrirRastreamento,),


          _itemMenu( Icons.receipt_long_outlined,
              'Pedidos',
              false,
              onTap: _abrirPedidos,),

          _itemMenu(Icons.people_outline,
              'Clientes',
              false,
              onTap: _abrirClientes,),

          _itemMenu(
              Icons.badge_outlined,
              'Funcionários',
              false,
              onTap: _abrirFuncionarios,
          ),
          const Spacer(),
          const Divider(color: Color(0xFF34343B)),
          _itemMenu(Icons.settings_outlined, 'Configurações', false),
          _itemMenu(Icons.logout_rounded, 'Sair', false),
          const SizedBox(height: 18),
        ],
      ),
    );
  }

  
Widget _itemMenu(
  IconData icone,
  String titulo,
  bool selecionado, {
  VoidCallback? onTap,
}) {
  return _MenuItem(
    icone: icone,
    titulo: titulo,
    selecionado: selecionado,
    onTap: onTap == null
        ? null
        : () {
            final scaffold = _scaffoldKey.currentState;
            final drawerAberto = scaffold?.isDrawerOpen ?? false;

            if (drawerAberto) {
              scaffold!.closeDrawer();

              Future.delayed(
                const Duration(milliseconds: 250),
                () {
                  if (mounted) {
                    onTap();
                  }
                },
              );
            } else {
              onTap();
            }
          },
  );
}

  Widget _cabecalho(bool desktop) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 25),
      decoration: const BoxDecoration(
        color: dashBranco,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE7E7EA)),
        ),
      ),
      child: Row(
        children: [
          if (!desktop)
            Builder(
              builder: (context) => IconButton(
                tooltip: 'Abrir menu',
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
                icon: const Icon(
                  Icons.menu_rounded,
                  color: dashGrafite,
                  size: 27,
                ),
              ),
            ),
          const Spacer(),
          const Icon(
            Icons.account_circle_outlined,
            color: dashGrafite,
            size: 27,
          ),
          const SizedBox(width: 10),
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Administrador',
                style: TextStyle(
                  color: dashGrafite,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              Text(
                'Acesso administrativo',
                style: TextStyle(
                  color: dashCinza,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tituloDashboard() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dashboard',
          style: TextStyle(
            color: dashGrafite,
            fontSize: 27,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Acompanhe os indicadores da operação.',
          style: TextStyle(
            color: dashCinza,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _filtros() {
    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: ['Semanal', 'Mensal', 'Personalizado'].map((periodo) {
        final selecionado = periodoSelecionado == periodo;

        return ChoiceChip(
          label: Text(periodo),
          selected: selecionado,
          selectedColor: dashAmarelo,
          backgroundColor: dashBranco,
          side: BorderSide(
            color: selecionado ? dashAmarelo : const Color(0xFFE1E1E5),
          ),
          labelStyle: TextStyle(
            color: dashGrafite,
            fontWeight: selecionado ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
          onSelected: (_) {
            setState(() {
              periodoSelecionado = periodo;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _indicadores(double largura) {
    final int colunas = largura >= 1100
        ? 4
        : largura >= 600
            ? 2
            : 1;

    return GridView.count(
      crossAxisCount: colunas,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: colunas == 1 ? 3.2 : 1.55,
      children: [
        _cardIndicador(
          'Pedidos entregues',
          '128',
          Icons.check_circle_outline,
          const Color(0xFF26865C),
          '+12% no período',
        ),
        _cardIndicador(
          'Materiais enviados',
          '46',
          Icons.local_shipping_outlined,
          const Color(0xFF3979B8),
          'Remessas enviadas',
        ),
        _cardIndicador(
          'Materiais retornados',
          '38',
          Icons.inventory_2_outlined,
          const Color(0xFF8A6BB5),
          'Retornos registrados',
        ),
        _cardIndicador(
          'Pendentes de retorno',
          '8',
          Icons.pending_actions_outlined,
          const Color(0xFFD28B24),
          'Aguardando retorno',
        ),
      ],
    );
  }

  Widget _cardIndicador(
    String titulo,
    String valor,
    IconData icone,
    Color cor,
    String descricao,
  ) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: dashBranco,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE7E7EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    color: dashCinza,
                    fontSize: 12,
                  ),
                ),
              ),
              Icon(icone, color: cor, size: 22),
            ],
          ),
          Text(
            valor,
            style: const TextStyle(
              color: dashGrafite,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            descricao,
            style: TextStyle(
              color: cor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tituloSecao(String titulo, String subtitulo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            color: dashGrafite,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitulo,
          style: const TextStyle(
            color: dashCinza,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _grafico() {
    final valores = [0.45, 0.65, 0.50, 0.85, 0.60, 0.95, 0.72];
    final dias = ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM'];

    return Container(
      height: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dashBranco,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE7E7EA)),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.bar_chart_rounded, color: dashAmarelo, size: 22),
              SizedBox(width: 8),
              Text(
                'Volumes movimentados',
                style: TextStyle(
                  color: dashGrafite,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(valores.length, (index) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: valores[index],
                              child: Container(
                                decoration: BoxDecoration(
                                  color: index == 5
                                      ? dashAmarelo
                                      : const Color(0xFF34343B),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(5),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          dias[index],
                          style: const TextStyle(
                            color: dashCinza,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _historico() {
    final atividades = [
      (
        'Pedido entregue',
        'Cliente Industrial A',
        'Hoje, 10:35',
        Icons.check_circle,
      ),
      (
        'Remessa enviada',
        'Galvanização a fogo',
        'Hoje, 09:20',
        Icons.local_shipping,
      ),
      (
        'Retorno registrado',
        'Pintura eletrostática',
        'Ontem, 16:40',
        Icons.inventory_2,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: dashBranco,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE7E7EA)),
      ),
      child: Column(
        children: atividades.map((atividade) {
          return ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: dashAmarelo.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                atividade.$4,
                color: dashGrafite,
                size: 20,
              ),
            ),
            title: Text(
              atividade.$1,
              style: const TextStyle(
                color: dashGrafite,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            subtitle: Text(
              atividade.$2,
              style: const TextStyle(
                color: dashCinza,
                fontSize: 11,
              ),
            ),
            trailing: Text(
              atividade.$3,
              style: const TextStyle(
                color: dashCinza,
                fontSize: 10,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}


class _MenuItem extends StatefulWidget {
  final IconData icone;
  final String titulo;
  final bool selecionado;
  final VoidCallback? onTap;

  const _MenuItem({
    required this.icone,
    required this.titulo,
    required this.selecionado,
    this.onTap,
  });

  @override
  State<_MenuItem> createState() => _MenuItemState();
}

class _MenuItemState extends State<_MenuItem> {
  bool _mouseSobre = false;

  @override
  Widget build(BuildContext context) {
    final Color corFundo = _mouseSobre
        ? dashAmarelo
        : widget.selecionado
            ? const Color(0xFF34343B)
            : Colors.transparent;

    final Color corTexto = _mouseSobre
        ? dashGrafite
        : widget.selecionado
            ? dashBranco
            : const Color(0xFFB8B8C0);

    final Color corIcone = _mouseSobre
        ? dashGrafite
        : widget.selecionado
            ? dashAmarelo
            : const Color(0xFFB8B8C0);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() {
          _mouseSobre = true;
        });
      },
      onExit: (_) {
        setState(() {
          _mouseSobre = false;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        margin: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: corFundo,
          borderRadius: BorderRadius.circular(9),
        ),
        child: ListTile(
          dense: true,
          leading: Icon(
            widget.icone,
            color: corIcone,
            size: 21,
          ),
          title: Text(
            widget.titulo,
            style: TextStyle(
              color: corTexto,
              fontSize: 13,
              fontWeight: _mouseSobre || widget.selecionado
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
          onTap: widget.onTap,
        ),
      ),
    );
  }
}