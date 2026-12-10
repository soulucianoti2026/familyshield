import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

const navy = Color(0xff14233b),
    dark = Color(0xff0c162a),
    teal = Color(0xff007f86),
    muted = Color(0xff56667b),
    mint = Color(0xffddf6ed),
    blush = Color(0xfffff0ef),
    red = Color(0xffa92f35),
    background = Color(0xfff4f8fb);
ThemeData appTheme() => ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: background,
  colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: teal),
  fontFamily: 'Inter',
  textTheme: const TextTheme(
    bodyMedium: TextStyle(fontSize: 16, height: 1.4, color: muted),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.all(15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xffdae3eb)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xffdae3eb)),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(double.infinity, 54),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
);

Widget title(String text, {double size = 30, Color color = navy}) => Text(
  text,
  style: TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w700,
    height: 1.4,
    color: color,
  ),
);
Widget label(String text, {Color color = teal}) => Text(
  text,
  style: TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 1.4,
    color: color,
  ),
);
Widget stack(List<Widget> children, {double gap = 12}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    for (var i = 0; i < children.length; i++) ...[
      if (i > 0) SizedBox(height: gap),
      children[i],
    ],
  ],
);
Widget panel(
  List<Widget> children, {
  Color color = Colors.white,
  double padding = 16,
  double gap = 12,
}) => Container(
  padding: EdgeInsets.all(padding),
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(16),
  ),
  child: stack(children, gap: gap),
);
Widget badge(String text, {bool danger = false}) => Align(
  alignment: Alignment.centerLeft,
  child: Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: danger ? const Color(0xffffdad7) : mint,
      borderRadius: BorderRadius.circular(8),
    ),
    child: label(text, color: danger ? red : teal),
  ),
);
Widget brand() => panel(
  [
    Row(
      children: [
        Image.asset(
          'assets/images/digital_protect.png',
          width: 122,
          height: 104,
          fit: BoxFit.contain,
          semanticLabel: 'Digital Protect',
        ),
        const SizedBox(width: 14),
        Expanded(
          child: stack([
            const Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'FAMILY\n',
                    style: TextStyle(color: Color(0xffbce7cc)),
                  ),
                  TextSpan(text: 'SHIELD'),
                ],
              ),
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w700,
                height: 1.4,
                color: Colors.white,
              ),
            ),
            const Text(
              'por Digital Protect',
              style: TextStyle(fontSize: 12, color: Color(0xffbce7cc)),
            ),
          ]),
        ),
      ],
    ),
  ],
  color: dark,
  padding: 12,
);

class AppPage extends StatelessWidget {
  const AppPage({super.key, required this.children, this.bottom, this.back});
  final List<Widget> children;
  final Widget? bottom;
  final String? back;
  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: bottom,
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: stack([
              if (back != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: Text(back!),
                  ),
                ),
              ...children,
            ], gap: 20),
          ),
        ),
      ),
    ),
  );
}

class AppField extends StatelessWidget {
  const AppField(
    this.labelText,
    this.controller, {
    super.key,
    this.validator,
    this.type = TextInputType.text,
    this.lines = 1,
    this.obscure = false,
  });
  final String labelText;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType type;
  final int lines;
  final bool obscure;
  @override
  Widget build(BuildContext context) => stack([
    Text(
      labelText,
      style: const TextStyle(
        color: navy,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    ),
    TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: type,
      maxLines: lines,
      obscureText: obscure,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(hintText: labelText),
    ),
  ], gap: 6);
}

class AppNav extends StatelessWidget {
  const AppNav({super.key, required this.onSelect, this.selected = 0});
  final ValueChanged<int> onSelect;
  final int selected;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          for (var i = 0; i < 4; i++)
            Expanded(
              child: InkWell(
                onTap: () => onSelect(i),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        'assets/icons/${[selected == 0 ? 'home' : 'home_inactive', 'activity', 'learn', selected == 3 ? 'settings_active' : 'settings'][i]}.svg',
                        width: 24,
                        height: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ['Início', 'Atividade', 'Aprender', 'Ajustes'][i],
                        style: TextStyle(
                          fontSize: 11,
                          color: i == selected ? teal : muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

const privacyFooter = SafeArea(
  top: false,
  child: Padding(
    padding: EdgeInsets.all(18),
    child: Text(
      'Seus dados protegidos. No seu controle.',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 12, color: muted),
    ),
  ),
);
Widget saveError(String? error) => error == null
    ? const SizedBox.shrink()
    : Text(
        error,
        style: const TextStyle(color: red),
        semanticsLabel: error,
      );
