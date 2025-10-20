import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;
import 'package:simple_animations/simple_animations.dart';
import 'package:testapp/presentation/screens/home/home_screen.dart';
import 'package:testapp/presentation/screens/login/registrer_Screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Definimos el nuevo tema
    final newTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF1D0B2E), // Morado Oscuro
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFF39C12), // Naranja/Dorado Vibrante
        primary: const Color(0xFFF39C12),
        background: const Color(0xFF1D0B2E),
        brightness: Brightness.dark,
      ),
      // Usamos Google Fonts para una tipografía más profesional
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(
          0xFF2A1C3E,
        ), // Un morado un poco más claro para los campos
        labelStyle: TextStyle(color: Colors.grey[400]),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF39C12)),
        ),
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: newTheme,
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _documentController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showDocumentError = false;
  bool _showPasswordError = false;
  bool _showInvalidCredentialsError = false;
  bool _obscureText = true;

  @override
  void dispose() {
    _documentController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _validateAndSubmit() async {
    setState(() {
      _showDocumentError = _documentController.text.isEmpty;
      _showPasswordError = _passwordController.text.isEmpty;
      _showInvalidCredentialsError = false;
    });

    if (_showDocumentError || _showPasswordError) return;

    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString('users') ?? '[]';
    final List<dynamic> users = jsonDecode(usersJson);

    var userFound = users.firstWhere(
      (user) =>
          user['document'] == _documentController.text &&
          user['password'] == _passwordController.text,
      orElse: () => null,
    );

    if (userFound != null) {
      // Inicio de sesión exitoso
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Bienvenido de vuelta, ${userFound['name']}!'),
          backgroundColor: Colors.green[600],
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );
    } else {
      // Credenciales inválidas
      setState(() {
        _showInvalidCredentialsError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Fondo animado de la aplicación
          const BankingAnimationBackground(),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // --- Nuevo Logo de Dallet Digital ---
                      Column(
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 60,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          RichText(
                            text: TextSpan(
                              style: Theme.of(context).textTheme.headlineLarge,
                              children: [
                                TextSpan(
                                  text: 'Wallet',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                TextSpan(
                                  text: ' Digital',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tu cartera, a tu manera.',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: Colors.grey[400]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 48),

                      // --- Mensaje de error de credenciales ---
                      if (_showInvalidCredentialsError)
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 24),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.red.shade300,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            'Documento o contraseña incorrectos. Inténtalo de nuevo.',
                            style: TextStyle(color: Colors.red[200]),
                            textAlign: TextAlign.center,
                          ),
                        ),

                      // --- Campo de Documento ---
                      TextField(
                        controller: _documentController,
                        decoration: InputDecoration(
                          labelText: 'Documento de Identificación',
                          prefixIcon: const Icon(
                            Icons.badge_outlined,
                            color: Color(0xFFF39C12),
                          ),
                          errorText:
                              _showDocumentError
                                  ? 'Este campo es obligatorio'
                                  : null,
                          labelStyle: TextStyle(color: Colors.grey[300]),
                          filled: true,
                          fillColor: const Color(0xFF2A1C3E),
                        ),
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                      const SizedBox(height: 20),

                      // --- Campo de Contraseña ---
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscureText,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(
                            Icons.vpn_key_outlined,
                            color: Color(0xFFF39C12),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureText
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Color(0xFFF39C12),
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureText = !_obscureText;
                              });
                            },
                          ),
                          errorText:
                              _showPasswordError
                                  ? 'Este campo es obligatorio'
                                  : null,
                          labelStyle: TextStyle(color: Colors.grey[300]),
                          filled: true,
                          fillColor: const Color(0xFF2A1C3E),
                        ),
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 12),

                      // --- Botón de Olvidé mi contraseña ---
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {},
                          child: Text(
                            '¿Olvidaste tu contraseña?',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // --- Botón de Iniciar Sesión con degradado ---
                      InkWell(
                        onTap: _validateAndSubmit,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Theme.of(context).colorScheme.primary,
                                const Color(0xFFD68910),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withOpacity(0.4),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const Text(
                            'Iniciar Sesión',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1D0B2E),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // --- Enlace de Registro ---
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '¿No tienes una cuenta?',
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RegisterScreen(),
                                ),
                              );
                            },
                            child: Text(
                              'Regístrate ahora',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BankingAnimationBackground extends StatelessWidget {
  const BankingAnimationBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base gradient background
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF1D0B2E).withOpacity(0.2),
                const Color(0xFF5C2D5C).withOpacity(0.3),
              ],
            ),
          ),
        ),

        // Nueva animación: Red de nodos y líneas de conexión
        const ConnectedNodesAnimation(),

        // Nueva animación: Patrón de circuito impreso
        const CircuitBoardAnimation(),

        // Nueva animación: Bitcoins flotantes
        const FloatingBitcoinsAnimation(),
      ],
    );
  }
}

// --- Nuevas clases de animación de fondo ---

class ConnectedNodesAnimation extends StatelessWidget {
  const ConnectedNodesAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 2 * math.pi),
        duration: const Duration(seconds: 30),
        builder: (context, value, child) {
          return CustomPaint(
            painter: ConnectedNodesPainter(
              animation: value,
              primaryColor: const Color(0xFFF39C12).withOpacity(0.6),
            ),
          );
        },
      ),
    );
  }
}

class ConnectedNodesPainter extends CustomPainter {
  final double animation;
  final Color primaryColor;
  final List<Offset> points = List.generate(
    20,
    (index) => Offset(
      math.Random(index).nextDouble(),
      math.Random(index * 2).nextDouble(),
    ),
  );

  ConnectedNodesPainter({required this.animation, required this.primaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = primaryColor
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke;

    final dotPaint =
        Paint()
          ..color = primaryColor.withOpacity(0.8)
          ..style = PaintingStyle.fill;

    // Draw lines between nearby points
    for (int i = 0; i < points.length; i++) {
      for (int j = i + 1; j < points.length; j++) {
        final point1 = points[i];
        final point2 = points[j];
        final distance =
            (Offset(point1.dx * size.width, point1.dy * size.height) -
                    Offset(point2.dx * size.width, point2.dy * size.height))
                .distance;

        if (distance < size.width / 4) {
          paint.color = primaryColor.withOpacity(
            1 - distance / (size.width / 4),
          );
          canvas.drawLine(
            Offset(point1.dx * size.width, point1.dy * size.height),
            Offset(point2.dx * size.width, point2.dy * size.height),
            paint,
          );
        }
      }
    }

    // Draw animated dots
    for (var point in points) {
      final animatedRadius = 3 + math.sin(animation + point.dx * 10) * 2;
      canvas.drawCircle(
        Offset(point.dx * size.width, point.dy * size.height),
        animatedRadius,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(ConnectedNodesPainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}

class CircuitBoardAnimation extends StatelessWidget {
  const CircuitBoardAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 10),
        duration: const Duration(seconds: 45),
        builder: (context, value, child) {
          return CustomPaint(
            painter: CircuitBoardPainter(
              animation: value,
              circuitColor: const Color(0xFFF39C12).withOpacity(0.2),
            ),
          );
        },
      ),
    );
  }
}

class CircuitBoardPainter extends CustomPainter {
  final double animation;
  final Color circuitColor;

  CircuitBoardPainter({required this.animation, required this.circuitColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = circuitColor
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;

    // Draw horizontal and vertical lines with a slight wave
    for (int i = 0; i < size.height / 50; i++) {
      final y = (i * 50.0) + math.sin(animation + i) * 10;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    for (int i = 0; i < size.width / 50; i++) {
      final x = (i * 50.0) + math.cos(animation + i) * 10;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(CircuitBoardPainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}

class FloatingBitcoinsAnimation extends StatelessWidget {
  const FloatingBitcoinsAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(seconds: 120),
        builder: (context, value, child) {
          return CustomPaint(
            painter: FloatingBitcoinsPainter(
              animation: value,
              bitcoinColor: const Color(0xFFF39C12),
            ),
          );
        },
      ),
    );
  }
}

class FloatingBitcoinsPainter extends CustomPainter {
  final double animation;
  final Color bitcoinColor;

  FloatingBitcoinsPainter({
    required this.animation,
    required this.bitcoinColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(1);
    final numBitcoins = 15;
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    for (int i = 0; i < numBitcoins; i++) {
      final speed = 0.3 + random.nextDouble() * 0.7;
      final x = (random.nextDouble() * size.width);
      final startY = -100.0 - (i * 50);
      final y =
          (startY + (animation * speed * size.height * 2)) %
              (size.height + 200) -
          100;

      final textStyle = TextStyle(
        color: bitcoinColor.withOpacity(0.5 + random.nextDouble() * 0.5),
        fontSize: 30 + random.nextDouble() * 20,
        fontWeight: FontWeight.bold,
      );

      textPainter.text = TextSpan(text: '₿', style: textStyle);
      textPainter.layout();

      final bitcoinX = x - textPainter.width / 2;
      final bitcoinY = y - textPainter.height / 2;

      canvas.save();
      canvas.translate(bitcoinX, bitcoinY);
      canvas.rotate(animation * math.pi * 2);
      textPainter.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(FloatingBitcoinsPainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}
