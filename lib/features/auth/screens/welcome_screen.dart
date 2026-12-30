import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import '../../../core/router/app_router.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  // Estado que controla toda la animación
  bool _isUnlocked = false;

  // Duración y curva de movimiento (easeOutCubic se siente muy fluida y moderna)
  static const _animDuration = Duration(milliseconds: 700);
  static const _animCurve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. Detecta el gesto de deslizar en toda la pantalla
      body: GestureDetector(
        onVerticalDragEnd: (details) {
          // primaryVelocity negativa = el usuario deslizó hacia ARRIBA
          if (details.primaryVelocity != null && details.primaryVelocity! < -200) {
            setState(() => _isUnlocked = true);
          }
          // primaryVelocity positiva = el usuario deslizó hacia ABAJO (vuelve al inicio)
          else if (details.primaryVelocity != null && details.primaryVelocity! > 200) {
            setState(() => _isUnlocked = false);
          }
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: AppColors.mainGradient,
          ),
          child: SafeArea(
            bottom: false, // Evita que el SafeArea agregue espacio extra en la parte inferior
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Stack(
                children: [
                  // 2. LOGO Y TÍTULO: Se mueven hacia arriba y se encogen al desbloquear
                  AnimatedAlign(
                    duration: _animDuration,
                    curve: _animCurve,
                    alignment: _isUnlocked
                        ? const Alignment(0, -0.65) // Arriba
                        : Alignment.center,         // Centro inicial
                    child: AnimatedScale(
                      duration: _animDuration,
                      curve: _animCurve,
                      scale: _isUnlocked ? 0.85 : 1.0,
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Hero(tag: 'app-logo', child: Icon(
                            Icons.radar_rounded,
                            size: 100,
                            color: AppColors.accentLilac,
                          )),
                          SizedBox(height: 20),
                          Text(
                            'GPS Tracker',
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Monitorea tus dispositivos en tiempo real\ndesde cualquier lugar.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

 // 3. INDICADOR QUE SALE DESDE ABAJO DE LA PANTALLA
Align(
  alignment: Alignment.bottomCenter,
  child: IgnorePointer(
    ignoring: _isUnlocked,
    child: AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: _isUnlocked ? 0.0 : 1.0,
      child: Container(
        width: double.infinity, // Ocupa todo el ancho (si la quieres más angosta, borra esta línea)
        padding: const EdgeInsets.only(
          top: 26,
          bottom: 10, // Espacio interno para la barra de navegación del teléfono
          left: 24,
          right: 24,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          // Redondea SOLO arriba para que parezca que sale desde abajo
          borderRadius: const BorderRadius.vertical(
            top: Radius.elliptical(180, 80),
          ),
          // Borde solo arriba y a los lados (sin línea abajo)
          border: Border(
            top: BorderSide(
              color: AppColors.accentLilac.withValues(alpha: 0.5),
              width: 1.5,
            ),
            left: BorderSide(
              color: AppColors.accentLilac.withValues(alpha: 0.5),
              width: 1.5,
            ),
            right: BorderSide(
              color: AppColors.accentLilac.withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryNeon.withValues(alpha: 0.2),
              blurRadius: 16,
              offset: const Offset(0, -4), // Sombra proyectada hacia arriba
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.keyboard_arrow_up_rounded,
              color: AppColors.accentLilac,
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              'Desliza hacia arriba para comenzar',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    ),
  ),
),

                  // 4. BOTONES DE LOGIN Y REGISTRO: Suben y aparecen suavemente
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: IgnorePointer(
                      ignoring: !_isUnlocked, // No se pueden presionar mientras están ocultos
                      child: AnimatedSlide(
                        duration: _animDuration,
                        curve: _animCurve,
                        // Offset(0, 1) los empuja fuera de la vista hacia abajo; Offset.zero es su lugar
                        offset: _isUnlocked ? Offset.zero : const Offset(0, 0.4),
                        child: AnimatedOpacity(
                          duration: _animDuration,
                          curve: _animCurve,
                          opacity: _isUnlocked ? 1.0 : 0.0,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 20.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(
                                  height: 52,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        AppRouter.slideFade(const LoginScreen()),
                                      );
                                    },
                                    child: const Text(
                                      'Iniciar Sesión',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  height: 52,
                                  child: OutlinedButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        AppRouter.slideFade(const RegisterScreen()),
                                      );
                                    },
                                    child: const Text(
                                      'Crear una cuenta',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}