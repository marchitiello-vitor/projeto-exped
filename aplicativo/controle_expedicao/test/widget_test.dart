
import 'package:flutter_test/flutter_test.dart';
import 'package:controle_expedicao/main.dart';

void main() {
  testWidgets('Aplicativo Controle de Expedição inicia',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ControleExpedicaoApp());

    expect(find.text('CONTROLE DE'), findsOneWidget);
    expect(find.text('EXPEDIÇÃO'), findsOneWidget);
    expect(find.text('Bem-vindo!'), findsOneWidget);
    expect(find.text('ENTRAR'), findsOneWidget);
  });
}
