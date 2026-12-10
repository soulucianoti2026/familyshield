import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/local_repository.dart';
import 'features/registration/registration_page.dart';
import 'features/contacts/contacts_page.dart';
import 'features/home/home_page.dart';
import 'integration/flutter2_contract.dart';
import 'ui/design.dart';
import 'ui/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FamilyShieldStartup());
}

class FamilyShieldStartup extends StatefulWidget {
  const FamilyShieldStartup({super.key});
  @override
  State<FamilyShieldStartup> createState() => _FamilyShieldStartupState();
}

class _FamilyShieldStartupState extends State<FamilyShieldStartup> {
  final repository = LocalRepository(SharedPreferencesAsync());
  bool ready = false;
  String? error;
  @override
  void initState() {
    super.initState();
    initialize();
  }

  Future<void> initialize() async {
    setState(() => error = null);
    try {
      await Future.wait([
        repository.load().then((_) => repository.capture.start(repository)),
        Future<void>.delayed(const Duration(seconds: 3)),
      ]);
      if (mounted) setState(() => ready = true);
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'Não foi possível ler os dados locais. Seus registros foram preservados.',
        );
      }
    }
  }

  @override
  void dispose() {
    repository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ready
      ? FamilyShieldApp(repository: repository)
      : MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: appTheme(),
          home: SplashScreen(error: error, onRetry: initialize),
        );
}

class FamilyShieldApp extends StatelessWidget {
  const FamilyShieldApp({
    super.key,
    required this.repository,
    this.flutter2Builder,
  });
  final LocalRepository repository;
  final Flutter2Builder? flutter2Builder;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Family Shield',
    debugShowCheckedModeBanner: false,
    theme: appTheme(),
    home: Builder(
      builder: (context) {
        final integration = Flutter2Integration(builder: flutter2Builder);
        void home() => Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (_) =>
                HomePage(repository: repository, integration: integration),
          ),
          (_) => false,
        );
        return repository.onboarded
            ? HomePage(repository: repository, integration: integration)
            : RegistrationPage(
                repository: repository,
                onContinue: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ContactsPage(repository: repository, onContinue: home),
                  ),
                ),
              );
      },
    ),
  );
}
