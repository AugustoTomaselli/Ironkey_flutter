import 'dart:math'; // Biblioteca para gerar números aleatórios
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Necessário para usar a Área de Transferência (Clipboard)
import 'app_theme.dart'; // Importa o arquivo de cores e temas que criamos

// O ponto de partida do seu aplicativo [cite: 66]
void main() {
  runApp(const MyApp()); // runApp: comando que inicia a execução do app [cite: 68]
}

// Interface: um contrato que define as regras que os geradores devem seguir [cite: 251-255]
abstract interface class PasswordGenerator {
  String generate(int length); // Método (função) que toda classe de senha deve ter [cite: 254]
}

// Classe que gera apenas números (PIN) [cite: 270, 276]
class PinPasswordGenerator implements PasswordGenerator {
  @override
  String generate(int length) {
    const digits = '0123456789';
    final random = Random();
    return List.generate(
      length,
      (_) => digits[random.nextInt(digits.length)],
    ).join(); // join: junta os números sorteados em um único texto [cite: 284]
  }
}

// Classe que gera senhas completas (Padrão) [cite: 285, 291]
class StandardPasswordGenerator implements PasswordGenerator {
  final bool includeUppercase;
  final bool includeLowercase;
  final bool includeNumbers;
  final bool includeSymbols;

  StandardPasswordGenerator({
    required this.includeUppercase,
    required this.includeLowercase,
    required this.includeNumbers,
    required this.includeSymbols,
  });

  @override
  String generate(int length) {
    final buffer = StringBuffer();
    // StringBuffer: uma ferramenta eficiente para "colar" pedaços de texto [cite: 302]
    if (includeUppercase) buffer.write('ABCDEFGHIJKLMNOPQRSTUVWXYZ');
    if (includeLowercase) buffer.write('abcdefghijklmnopqrstuvwxyz');
    if (includeNumbers) buffer.write('0123456789');
    if (includeSymbols) buffer.write('!@#\$%&*()-+=<>?');

    final chars = buffer.toString();
    if (chars.isEmpty) return '';
    final random = Random();
    return List.generate(
      length,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
  }
}

// O Widget raiz (base) do seu sistema [cite: 8, 71]
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp( // MaterialApp: componente que define o estilo visual do app [cite: 74]
      title: 'IronKey Demo',
      debugShowCheckedModeBanner: false, // Remove a faixa de "debug" do topo [cite: 75]
      
      // Aplicando os temas definidos no arquivo AppTheme [cite: 76-78]
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Alterna entre modo claro e escuro automaticamente
      
      // Define qual tela será exibida primeiro [cite: 79]
      home: const IronKeyScreen(),
    );
  }
}

// StatefulWidget: um componente visual que consegue mudar e se atualizar na tela [cite: 84-86]
class IronKeyScreen extends StatefulWidget {
  const IronKeyScreen({super.key});

  @override
  State<IronKeyScreen> createState() => IronKeyScreenState();
}

class IronKeyScreenState extends State<IronKeyScreen> {
  // Controller: ferramenta que controla e lê o que foi digitado no campo [cite: 151]
  final TextEditingController _passwordController = TextEditingController();
  
  // Variáveis para guardar as escolhas do usuário [cite: 146-148, 394-399]
  bool isEditable = true;
  double passwordLength = 12; // Slider trabalha com números quebrados (double) [cite: 375]
  bool isPin = false;
  bool includeUppercase = true;
  bool includeLowercase = true;
  bool includeNumbers = true;
  bool includeSymbols = false;

  @override
  void initState() {
    super.initState();
    // Listener: um "ouvido" que avisa quando o texto muda para atualizar os ícones [cite: 157]
    _passwordController.addListener(() {
      setState(() {}); // setState: avisa ao Flutter para redesenhar a tela [cite: 158]
    });
  }

  @override
  void dispose() {
    _passwordController.dispose(); // Limpa a memória ao fechar a tela [cite: 162]
    super.dispose();
  }

  // Função para copiar a senha para a memória do celular [cite: 189-194]
  void _copyPassword(String password) {
    Clipboard.setData(ClipboardData(text: password));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Senha copiada!')),
    );
  }

  // Lógica principal do botão "Gerar senha" [cite: 319-332, 428-441]
  void _onGeneratePressed() {
    // Polimorfismo: o código escolhe o gerador certo dependendo da escolha do usuário [cite: 320]
    final PasswordGenerator generator = isPin
        ? PinPasswordGenerator()
        : StandardPasswordGenerator(
            includeUppercase: includeUppercase,
            includeLowercase: includeLowercase,
            includeNumbers: includeNumbers,
            includeSymbols: includeSymbols,
          );

    final result = generator.generate(passwordLength.toInt());
    setState(() {
      _passwordController.text = result; // Exibe o resultado no campo [cite: 331]
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold( // Scaffold: estrutura básica de uma página [cite: 96]
      body: SafeArea( // SafeArea: evita que o conteúdo fique atrás da câmera frontal [cite: 97]
        child: SingleChildScrollView( // Permite rolar a tela se o conteúdo for grande
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Imagem redonda do Homem de Ferro [cite: 112, 116-125]
              ClipOval(
                child: SizedBox(
                  width: 150,
                  height: 150,
                  child: Image.asset(
                    'assets/images/ironman.png', // Caminho que configuramos no pubspec.yaml
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Blindagem total', // Título central do app [cite: 131]
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
              ),
              const SizedBox(height: 24),
              // Campo de entrada da senha [cite: 168-185]
              TextField(
                controller: _passwordController,
                enabled: isEditable,
                maxLength: passwordLength.toInt(),
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                  // Ícone de cópia aparece apenas se houver texto [cite: 176]
                  suffixIcon: _passwordController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.copy),
                          onPressed: () => _copyPassword(_passwordController.text),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              // Switch: botão de ativar/desativar a edição [cite: 339-354]
              Row(
                children: [
                  Icon(isEditable ? Icons.lock_open : Icons.lock),
                  const SizedBox(width: 8),
                  const Expanded(child: Text('Permite editar senha?')),
                  Switch(
                    value: isEditable,
                    onChanged: (value) {
                      setState(() {
                        isEditable = value;
                      });
                    },
                  ),
                ],
              ),
              Divider(color: colorScheme.outline), // Linha de separação [cite: 335-337]
              // Seleção de tipo de senha (Radio Buttons) [cite: 196-221]
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<bool>(
                      value: true,
                      groupValue: isPin,
                      title: const Text('PIN'),
                      onChanged: (value) => setState(() {
                        isPin = value!;
                        if (isPin) passwordLength = 4; // Ajuste automático para PIN
                      }),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<bool>(
                      value: false,
                      groupValue: isPin,
                      title: const Text('Senha padrão'),
                      onChanged: (value) => setState(() {
                        isPin = value!;
                      }),
                    ),
                  ),
                ],
              ),
              // Opções extras que aparecem apenas se a edição estiver permitida [cite: 362-363]
              if (isEditable) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Tamanho da senha ${passwordLength.toInt()}'),
                ),
                // Slider: bolinha deslizante para escolher o tamanho [cite: 365, 374-388]
                Slider(
                  value: passwordLength,
                  min: 4,
                  max: 12,
                  onChanged: (value) {
                    setState(() {
                      passwordLength = value;
                    });
                  },
                ),
                // Exercício: mostrar Checkboxes apenas se NÃO for PIN [cite: 444-445]
                if (!isPin) ...[
                  Row(
                    children: [
                      Expanded(
                        child: CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Maiúsculas'),
                          value: includeUppercase,
                          controlAffinity: ListTileControlAffinity.leading,
                          onChanged: (v) => setState(() => includeUppercase = v ?? false),
                        ),
                      ),
                      Expanded(
                        child: CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Minúsculas'),
                          value: includeLowercase,
                          controlAffinity: ListTileControlAffinity.leading,
                          onChanged: (v) => setState(() => includeLowercase = v ?? false),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
      // Botão fixo na base da tela para gerar a senha [cite: 101-105, 226-234]
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _onGeneratePressed,
            child: const Text('Gerar senha'),
          ),
        ),
      ),
    );
  }
}