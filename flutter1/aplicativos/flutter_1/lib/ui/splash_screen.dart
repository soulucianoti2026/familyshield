import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.error, this.onRetry});
  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.black,
      systemNavigationBarColor: Colors.black,
    ),
    child: Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 40,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Image.asset(
                        'assets/images/digital_protect_splash.png',
                        fit: BoxFit.contain,
                        semanticLabel:
                            'Digital Protect — Digital Security Apps',
                      ),
                    ),
                    const SizedBox(height: 36),
                    const Text(
                      'FAMILY SHIELD',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xffe1e7f0),
                        fontSize: 15,
                        letterSpacing: 4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Uma pausa pode evitar um golpe.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xff8b98ac), fontSize: 13),
                    ),
                    const SizedBox(height: 44),
                    if (error == null)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xff16cdf3),
                          semanticsLabel: 'Iniciando Family Shield',
                        ),
                      )
                    else ...[
                      Text(
                        error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: onRetry,
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
