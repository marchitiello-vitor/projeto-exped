
import 'package:flutter/material.dart';
import 'dashboard.dart';

void main() {
  runApp(const ControleExpedicaoApp());
}

const Color amarelo = Color(0xFFF4D119);
const Color grafite = Color(0xFF16161C);
const Color branco = Color(0xFFFEFEFE);
const Color cinza = Color(0xFF777780);

class ControleExpedicaoApp extends StatelessWidget {
  const ControleExpedicaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Controle de Expedição',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: grafite,
        colorScheme: ColorScheme.fromSeed(
          seedColor: amarelo,
          brightness: Brightness.light,
        ),
        fontFamily: 'Arial',
      ),
      home: const TelaLogin(),
    );
  }
}

class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  final TextEditingController usuarioController =
      TextEditingController();

  final TextEditingController senhaController =
      TextEditingController();

  bool ocultarSenha = true;

  @override
  void dispose() {
    usuarioController.dispose();
    senhaController.dispose();
    super.dispose();
  }

  void entrar() {
    if (usuarioController.text.trim().isEmpty ||
        senhaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe o usuário e a senha.'),
          backgroundColor: grafite,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DashboardPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool telaGrande = constraints.maxWidth >= 800;

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1050),
                  child: Container(
                    decoration: BoxDecoration(
                      color: branco,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: const Color(0xFF777780),
                        width: 0.2,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: telaGrande
                        ? Row(
                            children: [
                              Expanded(
                                child: _painelIdentidade(),
                              ),
                              Expanded(
                                child: _painelLogin(),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _painelIdentidade(compacto: true),
                              _painelLogin(),
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _painelIdentidade({bool compacto = false}) {
    return Container(
      constraints: BoxConstraints(
        minHeight: compacto ? 210 : 530,
      ),
      padding: const EdgeInsets.all(35),
      color: grafite,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: amarelo,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.inventory_2_rounded,
              size: 42,
              color: grafite,
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'CONTROLE DE\nEXPEDIÇÃO',
            style: TextStyle(
              color: branco,
              fontSize: 30,
              fontWeight: FontWeight.bold,
              height: 1.2,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 15),
          Container(
            width: 65,
            height: 5,
            decoration: BoxDecoration(
              color: amarelo,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          if (!compacto) ...[
            const SizedBox(height: 25),
            const Text(
              'Gestão, conferência e rastreabilidade '
              'de pedidos e volumes em um só lugar.',
              style: TextStyle(
                color: Color(0xFFCBCBD0),
                fontSize: 15,
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _painelLogin() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 35,
        vertical: 45,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Bem-vindo!',
            style: TextStyle(
              color: grafite,
              fontSize: 29,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Entre com suas credenciais para continuar.',
            style: TextStyle(
              color: cinza,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 35),
          const Text(
            'Usuário',
            style: TextStyle(
              color: grafite,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: usuarioController,
            decoration: InputDecoration(
              hintText: 'Digite seu usuário',
              prefixIcon: const Icon(Icons.person_outline),
              filled: true,
              fillColor: const Color(0xFFF4F4F5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Senha',
            style: TextStyle(
              color: grafite,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: senhaController,
            obscureText: ocultarSenha,
            onSubmitted: (_) => entrar(),
            decoration: InputDecoration(
              hintText: 'Digite sua senha',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    ocultarSenha = !ocultarSenha;
                  });
                },
                icon: Icon(
                  ocultarSenha
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
              filled: true,
              fillColor: const Color(0xFFF4F4F5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: entrar,
              style: ElevatedButton.styleFrom(
                backgroundColor: amarelo,
                foregroundColor: grafite,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: const Text(
                'ENTRAR',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 25),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shield_outlined,
                size: 17,
                color: cinza,
              ),
              SizedBox(width: 7),
              Flexible(
                child: Text(
                  'Acesso restrito a funcionários autorizados',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: cinza,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
