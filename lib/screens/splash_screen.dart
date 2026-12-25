import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/theme.dart';
import 'main_menu_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) Get.off(() => const MainMenuScreen());
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EmpireColors.bgDark,
      body: Center(
        child: FadeTransition(
          opacity: CurvedAnimation(parent: _anim, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1.0).animate(
              CurvedAnimation(parent: _anim, curve: Curves.easeOutBack),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    color: EmpireColors.accent,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(color: Color(0x55F59E0B), blurRadius: 28, spreadRadius: 2),
                    ],
                  ),
                  child: const Icon(Icons.construction_rounded, size: 46, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 18),
                const Text(
                  'DEMOLITION EMPIRE',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3.0,
                    color: EmpireColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'HEAVY MACHINERY  •  PHYSICS DESTRUCTION  •  RECYCLING',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                    color: EmpireColors.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
