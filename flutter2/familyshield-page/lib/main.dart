import 'package:flutter/material.dart';

const _navy = Color(0xFF091321);
const _navySoft = Color(0xFF0D1C2D);
const _ink = Color(0xFF142338);
const _muted = Color(0xFF526982);
const _teal = Color(0xFF52DED3);
const _pale = Color(0xFFF0F5F7);
const _line = Color(0xFFD5E0E7);

void main() {
  runApp(const FamilyShieldApp());
}

class FamilyShieldApp extends StatelessWidget {
  const FamilyShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Family Shield | Segurança digital para famílias',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: _navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _teal,
          primary: _teal,
          surface: Colors.white,
        ),
      ),
      home: const FamilyShieldPage(),
    );
  }
}

class FamilyShieldPage extends StatefulWidget {
  const FamilyShieldPage({super.key});

  @override
  State<FamilyShieldPage> createState() => _FamilyShieldPageState();
}

class _FamilyShieldPageState extends State<FamilyShieldPage> {
  final _benefitsKey = GlobalKey();
  final _partnersKey = GlobalKey();
  final _faqKey = GlobalKey();
  final _ctaKey = GlobalKey();
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOut,
      alignment: 0.08,
    );
  }

  void _submitInterest() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Obrigado pelo interesse! O envio online estará disponível em breve.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SelectionArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _SiteHeader(
                onBenefits: () => _scrollTo(_benefitsKey),
                onPartners: () => _scrollTo(_partnersKey),
                onGettingStarted: () => _scrollTo(_ctaKey),
                onQuestions: () => _scrollTo(_faqKey),
                onInterest: () => _scrollTo(_ctaKey),
              ),
              _HeroSection(
                onInterest: () => _scrollTo(_ctaKey),
                onLearnMore: () => _scrollTo(_benefitsKey),
              ),
              const _ProjectSignature(),
              _BenefitsSection(key: _benefitsKey),
              _PartnersSection(key: _partnersKey),
              _FaqSection(key: _faqKey),
              _InterestSection(
                key: _ctaKey,
                formKey: _formKey,
                emailController: _emailController,
                onSubmit: _submitInterest,
              ),
              const _SiteFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SiteHeader extends StatelessWidget {
  const _SiteHeader({
    required this.onBenefits,
    required this.onPartners,
    required this.onGettingStarted,
    required this.onQuestions,
    required this.onInterest,
  });

  final VoidCallback onBenefits;
  final VoidCallback onPartners;
  final VoidCallback onGettingStarted;
  final VoidCallback onQuestions;
  final VoidCallback onInterest;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _navy,
      child: _PageWidth(
        child: SizedBox(
          height: 80,
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 720) {
                return Row(
                  children: [
                    const _FamilyShieldBrand(compact: true),
                    const Spacer(),
                    PopupMenuButton<String>(
                      tooltip: 'Abrir menu',
                      icon: const Icon(Icons.menu, color: Colors.white),
                      padding: EdgeInsets.zero,
                      iconSize: 22,
                      color: _navySoft,
                      onSelected: (value) {
                        switch (value) {
                          case 'benefits':
                            onBenefits();
                          case 'partners':
                            onPartners();
                          case 'start':
                            onGettingStarted();
                          case 'faq':
                            onQuestions();
                          case 'interest':
                            onInterest();
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'benefits',
                          child: Text(
                            'Benefícios',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        PopupMenuItem(
                          value: 'partners',
                          child: Text(
                            'Sócios idealizadores',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        PopupMenuItem(
                          value: 'start',
                          child: Text(
                            'Como começar',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        PopupMenuItem(
                          value: 'faq',
                          child: Text(
                            'Perguntas frequentes',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        PopupMenuItem(
                          value: 'interest',
                          child: Text(
                            'Tenho interesse',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  const _FamilyShieldBrand(),
                  const Spacer(),
                  _HeaderLink(label: 'Benefícios', onPressed: onBenefits),
                  const SizedBox(width: 18),
                  _HeaderLink(
                    label: 'Como começar',
                    onPressed: onGettingStarted,
                  ),
                  const SizedBox(width: 18),
                  _HeaderLink(
                    label: 'Perguntas frequentes',
                    onPressed: onQuestions,
                  ),
                  const Spacer(),
                  _OutlineButton(
                    label: 'Tenho interesse',
                    onPressed: onInterest,
                    compact: true,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FamilyShieldBrand extends StatelessWidget {
  const _FamilyShieldBrand({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 32 : 36,
          height: compact ? 32 : 36,
          decoration: BoxDecoration(
            color: const Color(0xFF102C3A),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.shield_outlined,
            color: _teal,
            size: compact ? 19 : 21,
          ),
        ),
        SizedBox(width: compact ? 9 : 11),
        Text(
          'Family Shield',
          style: TextStyle(
            color: Color(0xFFF4F7FF),
            fontSize: compact ? 18 : 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

class _HeaderLink extends StatelessWidget {
  const _HeaderLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFFB7C7DA),
        padding: EdgeInsets.zero,
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      child: Text(label),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.onInterest, required this.onLearnMore});

  final VoidCallback onInterest;
  final VoidCallback onLearnMore;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _navy,
      child: _PageWidth(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 780;
              final copy = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF102A37),
                      border: Border.all(color: const Color(0xFF214451)),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      '●  SEGURANÇA DIGITAL PARA FAMÍLIAS',
                      style: TextStyle(
                        color: _teal,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text.rich(
                    TextSpan(
                      children: const [
                        TextSpan(
                          text: 'Sua família.\n',
                          style: TextStyle(color: Color(0xFFF3F6FF)),
                        ),
                        TextSpan(
                          text: 'Mais segura\non-line.',
                          style: TextStyle(color: _teal),
                        ),
                      ],
                    ),
                    style: TextStyle(
                      fontSize: isNarrow ? 46 : 62,
                      height: 0.99,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -2.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: Text(
                      'Family Shield é o projeto da Digital Protect para ajudar sua família a reconhecer riscos e criar hábitos digitais mais seguros.',
                      style: TextStyle(
                        color: Color(0xFFA8B9CE),
                        fontSize: 18,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _FilledButton(
                        label: 'Tenho interesse',
                        onPressed: onInterest,
                      ),
                      _OutlineButton(
                        label: 'Conhecer o projeto',
                        onPressed: onLearnMore,
                      ),
                    ],
                  ),
                ],
              );
              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    copy,
                    const SizedBox(height: 42),
                    const _SecurityIllustration(),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 5, child: copy),
                  const SizedBox(width: 40),
                  const Expanded(flex: 6, child: _SecurityIllustration()),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SecurityIllustration extends StatelessWidget {
  const _SecurityIllustration();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1672 / 941,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Image.asset(
          'modelos/shield.png',
          key: const ValueKey('hero-shield-image'),
          fit: BoxFit.cover,
          semanticLabel: 'Escudo Family Shield protegendo a família on-line',
        ),
      ),
    );
  }
}

class _ProjectSignature extends StatelessWidget {
  const _ProjectSignature();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0D192A),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: _PageWidth(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 600;
            return Flex(
              direction: compact ? Axis.vertical : Axis.horizontal,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: compact
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'UM PROJETO DA',
                      style: TextStyle(
                        color: Color(0xFFA9B9CC),
                        fontSize: 10,
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 18),
                    Image.asset(
                      'modelos/logo.png',
                      key: const ValueKey('digital-protect-logo'),
                      width: compact ? 112 : 176,
                      height: compact ? 75 : 88,
                      fit: BoxFit.contain,
                      semanticLabel: 'Logo Digital Protect',
                    ),
                  ],
                ),
                if (compact) const SizedBox(height: 8),
                const Text(
                  'Software house especializada em segurança digital',
                  style: TextStyle(color: Color(0xFFA9B9CC), fontSize: 14),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BenefitsSection extends StatelessWidget {
  const _BenefitsSection({super.key});

  static const _benefits = [
    (
      icon: Icons.travel_explore_outlined,
      title: 'Reconhecer riscos',
      description: 'Aprenda a desconfiar de links inesperados, mensagens suspeitas e pedidos de informação fora de contexto.',
    ),
    (
      icon: Icons.chat_bubble_outline,
      title: 'Conversar em família',
      description: 'Combine como pedir ajuda e o que fazer quando algo estranho aparecer na tela.',
    ),
    (
      icon: Icons.tune,
      title: 'Rever hábitos digitais',
      description: 'Revise, em família, quem pode ver o que vocês compartilham e como cada conta está protegida.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _pale,
      child: _PageWidth(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 72),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Eyebrow('01 / BENEFÍCIOS'),
              const SizedBox(height: 14),
              const Text(
                'Segurança digital que cabe na rotina.',
                style: TextStyle(
                  color: _ink,
                  fontSize: 42,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.6,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Pequenos cuidados ajudam a família a navegar, conversar e decidir com mais confiança.',
                style: TextStyle(color: _muted, fontSize: 18, height: 1.5),
              ),
              const SizedBox(height: 36),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth < 620
                      ? 1
                      : constraints.maxWidth < 950
                      ? 2
                      : 3;
                  final cardWidth =
                      (constraints.maxWidth - 18 * (columns - 1)) / columns;
                  return Wrap(
                    spacing: 18,
                    runSpacing: 18,
                    children: [
                      for (var index = 0; index < _benefits.length; index++)
                        SizedBox(
                          width: cardWidth,
                          child: _BenefitCard(
                            number: '0${index + 1}',
                            icon: _benefits[index].icon,
                            title: _benefits[index].title,
                            description: _benefits[index].description,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BenefitCard extends StatelessWidget {
  const _BenefitCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.description,
  });

  final String number;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 222),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFDEF5F1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: const Color(0xFF008C83), size: 21),
              ),
              const Spacer(),
              Text(
                number,
                style: const TextStyle(
                  color: _muted,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              color: _ink,
              fontSize: 23,
              height: 1.2,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(color: _muted, fontSize: 15, height: 1.55),
          ),
        ],
      ),
    );
  }
}

class _PartnersSection extends StatelessWidget {
  const _PartnersSection({super.key});

  static const _partners = [
    _Partner(
      name: 'Ewerton Santana Melo',
      photo: 'modelos/ewerton.jpeg',
      phone: '(81) 99772-0592',
      email: 'ewerthon_melo@estudante.sesisenai.org.br',
    ),
    _Partner(
      name: 'Lucas Silveira Portella',
      photo: 'modelos/lucas.jpeg',
      phone: '(41) 99244-1315',
      email: 'lucasportella@hotmail.com',
    ),
    _Partner(
      name: 'Luciano Azevedo Almeida',
      photo: 'modelos/luciano.jpeg',
      phone: '(47) 99140-8783',
      email: 'soulucianoti@gmail.com',
    ),
    _Partner(
      name: 'Marcelo Henrique Pereira Silva',
      photo: 'modelos/marcelo.jpeg',
      phone: '(91) 98254-4607',
      email: 'marcelo.henrique.96@hotmail.com',
    ),
    _Partner(
      name: 'Marco Antônio da Silva Fernandes',
      photo: 'modelos/marco.jpeg',
      phone: '(47) 99902-4628',
      email: 'marco.sfernandes@outlook.com',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: _PageWidth(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 72),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Eyebrow('02 / O PROJETO'),
              const SizedBox(height: 14),
              const Text(
                'Sócios idealizadores',
                style: TextStyle(
                  color: _ink,
                  fontSize: 42,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.6,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Conheça os participantes por trás do Family Shield.',
                style: TextStyle(color: _muted, fontSize: 18, height: 1.5),
              ),
              const SizedBox(height: 32),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth < 620
                      ? 1
                      : constraints.maxWidth < 950
                      ? 2
                      : 3;
                  final cardWidth =
                      (constraints.maxWidth - 18 * (columns - 1)) / columns;
                  return Wrap(
                    spacing: 18,
                    runSpacing: 18,
                    children: [
                      for (final partner in _partners)
                        SizedBox(
                          width: cardWidth,
                          child: _PartnerCard(partner: partner),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Partner {
  const _Partner({
    required this.name,
    required this.photo,
    required this.phone,
    required this.email,
  });

  final String name;
  final String photo;
  final String phone;
  final String email;
}

class _PartnerCard extends StatelessWidget {
  const _PartnerCard({required this.partner});

  final _Partner partner;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 176),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _pale,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              partner.photo,
              width: 82,
              height: 112,
              fit: BoxFit.cover,
              semanticLabel: 'Foto de ${partner.name}',
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  partner.name,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 17,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 12),
                _PartnerContact(
                  icon: Icons.phone_outlined,
                  label: partner.phone,
                ),
                const SizedBox(height: 8),
                _PartnerContact(icon: Icons.mail_outline, label: partner.email),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PartnerContact extends StatelessWidget {
  const _PartnerContact({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 15, color: const Color(0xFF008C83)),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: _muted, fontSize: 12, height: 1.4),
          ),
        ),
      ],
    );
  }
}

class _FaqSection extends StatelessWidget {
  const _FaqSection({super.key});

  static const _questions = [
    (
      question: 'O que é o Family Shield?',
      answer: 'É um projeto da Digital Protect voltado à segurança digital no dia a dia das famílias.',
    ),
    (
      question: 'Para quem é o projeto?',
      answer: 'Para pais, responsáveis e famílias que querem conversar sobre riscos on-line e adotar hábitos mais seguros juntos.',
    ),
    (
      question: 'Quem está por trás do Family Shield?',
      answer: 'A Digital Protect, uma software house especializada em segurança digital.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: _PageWidth(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 76),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 800;
              final intro = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _Eyebrow('04 / PERGUNTAS FREQUENTES'),
                  SizedBox(height: 16),
                  Text(
                    'Dúvidas sobre o\nFamily Shield?',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 42,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.6,
                    ),
                  ),
                  SizedBox(height: 14),
                  SizedBox(
                    width: 290,
                    child: Text(
                      'Saiba para quem é o projeto e quem está por trás dele.',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 16,
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              );
              final list = Column(
                children: [
                  for (var index = 0; index < _questions.length; index++)
                    _FaqItem(
                      number: '0${index + 1}',
                      question: _questions[index].question,
                      answer: _questions[index].answer,
                    ),
                ],
              );
              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [intro, const SizedBox(height: 32), list],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: constraints.maxWidth * 0.36, child: intro),
                  const SizedBox(width: 38),
                  Expanded(child: list),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FaqItem extends StatelessWidget {
  const _FaqItem({
    required this.number,
    required this.question,
    required this.answer,
  });

  final String number;
  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 34,
            child: Text(
              number,
              style: const TextStyle(
                color: Color(0xFF008C83),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  answer,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 15,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InterestSection extends StatelessWidget {
  const _InterestSection({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _navy,
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: _PageWidth(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 46, vertical: 42),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0D3741), Color(0xFF0E1B30)],
            ),
            border: Border.all(color: const Color(0xFF345266)),
            borderRadius: BorderRadius.circular(24),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 740;
              final message = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _Eyebrow('05 / TENHO INTERESSE', light: true),
                  SizedBox(height: 16),
                  Text(
                    'Quer acompanhar\no Family Shield?',
                    style: TextStyle(
                      color: Color(0xFFF3F6FF),
                      fontSize: 40,
                      height: 1.18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.4,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Deixe seu e-mail para receber novidades sobre o projeto.',
                    style: TextStyle(
                      color: Color(0xFFB0C3D2),
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ],
              );
              final form = Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Seu e-mail',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 9),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'voce@exemplo.com',
                        hintStyle: const TextStyle(color: Color(0xFFA8B9CC)),
                        prefixIcon: const Icon(
                          Icons.mail_outline,
                          color: Color(0xFFA8B9CC),
                          size: 18,
                        ),
                        filled: true,
                        fillColor: const Color(0xFF0B1727),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: const BorderSide(
                            color: Color(0xFF496276),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: const BorderSide(color: _teal),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: const BorderSide(color: Colors.orange),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: const BorderSide(color: Colors.orange),
                        ),
                      ),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty ||
                            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(email)) {
                          return 'Informe um e-mail válido.';
                        }
                        return null;
                      },
                      onFieldSubmitted: (_) => onSubmit(),
                    ),
                    const SizedBox(height: 10),
                    _FilledButton(
                      label: 'Registrar interesse',
                      onPressed: onSubmit,
                      expanded: true,
                      arrow: true,
                    ),
                  ],
                ),
              );
              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [message, const SizedBox(height: 28), form],
                );
              }
              return Row(
                children: [
                  Expanded(child: message),
                  const SizedBox(width: 48),
                  Expanded(child: form),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SiteFooter extends StatelessWidget {
  const _SiteFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _navy,
      padding: const EdgeInsets.only(bottom: 24),
      child: _PageWidth(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 600;
            return Column(
              children: [
                const Divider(color: Color(0xFF26384B), height: 1),
                const SizedBox(height: 20),
                Flex(
                  direction: compact ? Axis.vertical : Axis.horizontal,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const _DigitalProtectBrand(),
                    if (compact) const SizedBox(height: 16),
                    const Text(
                      'Family Shield · Um projeto da Digital Protect',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFFB2C1D2), fontSize: 13),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DigitalProtectBrand extends StatelessWidget {
  const _DigitalProtectBrand();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'modelos/logo.png',
      key: const ValueKey('digital-protect-logo'),
      width: 160,
      height: 80,
      fit: BoxFit.contain,
      semanticLabel: 'Logo Digital Protect',
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.label, {this.light = false});

  final String label;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: light ? _teal : const Color(0xFF008C83),
        fontSize: 11,
        letterSpacing: 1.4,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _FilledButton extends StatelessWidget {
  const _FilledButton({
    required this.label,
    required this.onPressed,
    this.expanded = false,
    this.arrow = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool expanded;
  final bool arrow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: expanded ? double.infinity : null,
      height: 48,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: _teal,
          foregroundColor: _navy,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label),
              if (arrow) ...[
                const SizedBox(width: 12),
                const Icon(Icons.arrow_forward, size: 18),
              ],
              if (!expanded && !arrow) ...[
                const SizedBox(width: 10),
                const Icon(Icons.arrow_forward, size: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({
    required this.label,
    required this.onPressed,
    this.compact = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: compact ? 44 : 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFF2F6FC),
          side: const BorderSide(color: Color(0xFF36536A)),
          padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label),
            if (compact) ...[
              const SizedBox(width: 10),
              const Icon(Icons.arrow_forward, color: _teal, size: 16),
            ],
          ],
        ),
      ),
    );
  }
}

class _PageWidth extends StatelessWidget {
  const _PageWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1248),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}
