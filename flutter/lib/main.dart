import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

void main() {
  runApp(const ProteierApp());
}

/// Web `globals.css` dark theme palette (oklch approximations).
abstract final class ProteierColors {
  static const background = Color(0xFF12141C);
  static const foreground = Color(0xFFFAFAFA);
  static const card = Color(0xFF1A1D26);
  static const primary = Color(0xFF5CC8E8);
  static const primaryForeground = Color(0xFF12141C);
  static const secondary = Color(0xFF2A2E3A);
  static const mutedForeground = Color(0xFFA6A6A6);
  static const accent = Color(0xFF6BAEE8);
  static const border = Color(0xFF3D4254);

  static const gradientStart = Color(0xFF22D3EE);
  static const gradientMid = Color(0xFF60A5FA);
  static const gradientEnd = Color(0xFF67E8F9);
}

/// Galaxy S26 — 6.3" FHD+ (2340×1080), ~3.0 density → 360×780 logical dp.
abstract final class GalaxyS26 {
  static const logicalWidth = 360.0;
  static const logicalHeight = 780.0;
  static const designSize = Size(logicalWidth, logicalHeight);
  static const devicePixelRatio = 3.0;
  static const horizontalPadding = 16.0;
  static const toolbarHeight = 56.0;
  static const statusBarInset = 28.0;
  static const bottomSafeInset = 34.0;
  static const cornerRadius = 28.0;

  static bool isPhoneWidth(double width) => width <= logicalWidth + 8;
}

/// Desktop/web preview: constrain UI to S26 viewport; pass-through on real phones.
class GalaxyS26Viewport extends StatelessWidget {
  const GalaxyS26Viewport({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    if (GalaxyS26.isPhoneWidth(media.size.width)) {
      return child;
    }

    return ColoredBox(
      color: const Color(0xFF0A0B10),
      child: Center(
        child: Container(
          width: GalaxyS26.logicalWidth,
          height: GalaxyS26.logicalHeight,
          decoration: BoxDecoration(
            color: ProteierColors.background,
            borderRadius: BorderRadius.circular(GalaxyS26.cornerRadius),
            border: Border.all(color: ProteierColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 48,
                spreadRadius: 4,
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: MediaQuery(
            data: media.copyWith(
              size: GalaxyS26.designSize,
              devicePixelRatio: GalaxyS26.devicePixelRatio,
              padding: const EdgeInsets.only(
                top: GalaxyS26.statusBarInset,
                bottom: GalaxyS26.bottomSafeInset,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class ProteierApp extends StatelessWidget {
  const ProteierApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PROTEIER',
      debugShowCheckedModeBanner: false,
      builder: (context, child) =>
          GalaxyS26Viewport(child: child ?? const SizedBox.shrink()),
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ProteierColors.background,
        colorScheme: const ColorScheme.dark(
          surface: ProteierColors.background,
          onSurface: ProteierColors.foreground,
          primary: ProteierColors.primary,
          onPrimary: ProteierColors.primaryForeground,
          secondary: ProteierColors.secondary,
          onSecondary: ProteierColors.foreground,
          outline: ProteierColors.border,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: ProteierColors.foreground),
          bodyMedium: TextStyle(color: ProteierColors.mutedForeground),
        ),
      ),
      home: const IntroScreen(),
    );
  }
}

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  final ScrollController _scrollController = ScrollController();
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final next = _scrollController.offset > 10;
    if (next != _scrolled) {
      setState(() => _scrolled = next);
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _showMobileMenu() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ProteierColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ProteierColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('헬루멘티'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('회원가입'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: ProteierColors.primary,
                    foregroundColor: ProteierColors.primaryForeground,
                  ),
                  child: const Text('로그인'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverAppBar(
                pinned: true,
                toolbarHeight: GalaxyS26.toolbarHeight,
                elevation: 0,
                scrolledUnderElevation: 0,
                backgroundColor: _scrolled
                    ? ProteierColors.background.withValues(alpha: 0.85)
                    : Colors.transparent,
                surfaceTintColor: Colors.transparent,
                flexibleSpace: _scrolled
                    ? ClipRect(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: ProteierColors.border.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    : null,
                title: const _ProteierLogo(compact: true),
                actions: [
                  IconButton(
                    onPressed: () {},
                    tooltip: '로그인',
                    icon: const Icon(Icons.login_rounded, size: 22),
                  ),
                  IconButton(
                    onPressed: _showMobileMenu,
                    tooltip: '메뉴',
                    icon: const Icon(Icons.menu_rounded, size: 24),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
              SliverToBoxAdapter(
                child: AnimatedBuilder(
                  animation: _ambientController,
                  builder: (context, child) => _HeroSection(
                    floatPhase: _ambientController.value,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: _PipelineSection()),
              const SliverToBoxAdapter(child: _AiExperimentPlanSection()),
              const SliverToBoxAdapter(child: _AchievementSection()),
              const SliverToBoxAdapter(child: _Footer()),
            ],
          ),
          Positioned(
            left: GalaxyS26.horizontalPadding,
            right: GalaxyS26.horizontalPadding,
            top: MediaQuery.paddingOf(context).top + GalaxyS26.toolbarHeight + 8,
            child: _CaptainSmithButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('선장 Smith 채팅 — 네이티브 화면 준비 중'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProteierLogo extends StatelessWidget {
  const _ProteierLogo({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 28 : 36,
          height: compact ? 28 : 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: const LinearGradient(
              colors: [
                ProteierColors.gradientStart,
                ProteierColors.gradientMid,
              ],
            ),
          ),
          child: const Icon(
            Icons.biotech_rounded,
            color: ProteierColors.primaryForeground,
            size: 18,
          ),
        ),
        const SizedBox(width: 10),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              ProteierColors.gradientStart,
              ProteierColors.gradientMid,
              ProteierColors.gradientEnd,
            ],
          ).createShader(bounds),
          child: Text(
            'PROTEIER',
            style: TextStyle(
              fontSize: compact ? 18 : 22,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _CaptainSmithButton extends StatelessWidget {
  const _CaptainSmithButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 1,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFD4D4D8)),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.chat_bubble_outline, size: 18, color: Colors.black),
              SizedBox(width: 8),
              Text(
                '선장 Smith 채팅',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.floatPhase});

  final double floatPhase;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    const headlineSize = 30.0;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: size.height * 0.82,
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: _HeroBackground()),
          Positioned(
            top: 108 + math.sin(floatPhase * math.pi * 2) * 6,
            right: size.width * 0.18,
            child: _FloatingNode(size: 12, color: ProteierColors.primary),
          ),
          Positioned(
            top: 180 + math.sin((floatPhase + 0.3) * math.pi * 2) * 8,
            right: size.width * 0.08,
            child: _FloatingNode(size: 8, color: ProteierColors.accent),
          ),
          Positioned(
            bottom: 160 + math.sin((floatPhase + 0.6) * math.pi * 2) * 10,
            left: size.width * 0.14,
            child: _FloatingNode(size: 14, color: ProteierColors.primary),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              GalaxyS26.horizontalPadding,
              GalaxyS26.toolbarHeight + 52,
              GalaxyS26.horizontalPadding,
              40,
            ),
            child: Column(
              children: [
                const _WeatherBadge(),
                const SizedBox(height: 24),
                const _GradientHeadline(
                  'Wet-Dry lab Integrated',
                  fontSize: headlineSize,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Drug discovery Pipeline Platform',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: ProteierColors.foreground,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'AI 기반 설계(Dry)와 실험적 검증(Wet)을 잇다',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: ProteierColors.mutedForeground,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                const _GeminiPromptCard(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBackground extends StatelessWidget {
  const _HeroBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CustomPaint(
          size: Size.infinite,
          painter: _GridPainter(),
        ),
        Positioned(
          top: MediaQuery.sizeOf(context).height * 0.1,
          right: MediaQuery.sizeOf(context).width * 0.02,
          child: _GlowOrb(
            size: 180,
            color: ProteierColors.primary.withValues(alpha: 0.2),
          ),
        ),
        Positioned(
          bottom: MediaQuery.sizeOf(context).height * 0.12,
          left: MediaQuery.sizeOf(context).width * 0.02,
          child: _GlowOrb(
            size: 140,
            color: ProteierColors.accent.withValues(alpha: 0.15),
          ),
        ),
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const step = 60.0;
    final paint = Paint()
      ..color = ProteierColors.primary.withValues(alpha: 0.03)
      ..strokeWidth = 1;

    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: 128,
            spreadRadius: 40,
          ),
        ],
      ),
    );
  }
}

class _FloatingNode extends StatelessWidget {
  const _FloatingNode({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.4),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 12,
          ),
        ],
      ),
    );
  }
}

class _WeatherBadge extends StatelessWidget {
  const _WeatherBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: ProteierColors.card.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: ProteierColors.border),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wb_sunny_outlined, size: 16, color: ProteierColors.primary),
          SizedBox(width: 8),
          Text(
            'Seoul · 22°C · 맑음',
            style: TextStyle(
              fontSize: 13,
              color: ProteierColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _GradientHeadline extends StatelessWidget {
  const _GradientHeadline(this.text, {required this.fontSize});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [
          ProteierColors.gradientStart,
          ProteierColors.gradientMid,
          ProteierColors.gradientEnd,
        ],
      ).createShader(bounds),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          height: 1.15,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _GeminiPromptCard extends StatefulWidget {
  const _GeminiPromptCard();

  @override
  State<_GeminiPromptCard> createState() => _GeminiPromptCardState();
}

class _GeminiPromptCardState extends State<_GeminiPromptCard> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 560),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ProteierColors.card.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ProteierColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '연구 아이디어를 입력하세요',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ProteierColors.foreground,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 3,
            style: const TextStyle(color: ProteierColors.foreground),
            decoration: InputDecoration(
              hintText: '예: FAD-glucose dehydrogenase 열 안정성 개선 전략',
              hintStyle: TextStyle(
                color: ProteierColors.mutedForeground.withValues(alpha: 0.7),
              ),
              filled: true,
              fillColor: ProteierColors.secondary.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: ProteierColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: ProteierColors.border),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PromptChip(
                label: '타겟 선정',
                onTap: () => _controller.text = '신약 타겟 후보를 우선순위화해줘',
              ),
              _PromptChip(
                label: '실험 설계',
                onTap: () => _controller.text = 'Wet Lab 검증 프로토콜을 제안해줘',
              ),
              _PromptChip(
                label: '구조 분석',
                onTap: () => _controller.text = '단백질 구조 안정성을 분석해줘',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () {
                final text = _controller.text.trim();
                if (text.isEmpty) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('프롬프트 전송: $text'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: const Text('AI에게 질문'),
              style: FilledButton.styleFrom(
                backgroundColor: ProteierColors.primary,
                foregroundColor: ProteierColors.primaryForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PromptChip extends StatelessWidget {
  const _PromptChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: ProteierColors.secondary,
      labelStyle: const TextStyle(
        color: ProteierColors.foreground,
        fontSize: 12,
      ),
      side: const BorderSide(color: ProteierColors.border),
    );
  }
}

class _PipelineSection extends StatelessWidget {
  const _PipelineSection();

  static const _pipelines = [
    _PipelineData(
      icon: Icons.public,
      subtitle: 'Discovery',
      title: 'Research Planning',
      description:
          '웹 크롤링으로 논문·특허·공개 DB 등 외부 자료를 수집·정리하고, 연구 타겟 후보와 실험·계산 계획을 수립하는 단계입니다.',
      features: ['Web Crawling', 'Literature Mining', 'Target Prioritization'],
    ),
    _PipelineData(
      icon: Icons.memory,
      subtitle: 'Dry Lab',
      title: 'Computational Design',
      description:
          'AlphaFold, RFdiffusion 등 AI·구조 예측 도구로 단백질을 in silico 설계하고, 후보별 실험 검증 전략·프로토콜 초안을 함께 제시합니다.',
      features: ['De Novo Design', 'Structure Prediction', 'Validation Blueprint'],
    ),
    _PipelineData(
      icon: Icons.bar_chart_rounded,
      subtitle: 'Analysis Hub',
      title: 'Integrated Data Analysis',
      description:
          '구조 생물학 데이터 시각화 및 분석 통합 환경. Wet-Dry 파이프라인 전 과정의 데이터를 한눈에 관리.',
      features: ['Data Visualization', 'Pipeline Tracking', 'Result Analytics'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: GalaxyS26.horizontalPadding,
        ),
        child: Column(
          children: [
            const Text(
              'CORE PIPELINE',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
                color: ProteierColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '통합 파이프라인 아키텍처',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: ProteierColors.foreground,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Research Planning부터 Computational Design까지, 신약 개발의 전 과정을 하나로',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: ProteierColors.mutedForeground,
              ),
            ),
            const SizedBox(height: 32),
            ..._pipelines.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _PipelineCard(data: p),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PipelineData {
  const _PipelineData({
    required this.icon,
    required this.subtitle,
    required this.title,
    required this.description,
    required this.features,
  });

  final IconData icon;
  final String subtitle;
  final String title;
  final String description;
  final List<String> features;
}

class _PipelineCard extends StatelessWidget {
  const _PipelineCard({required this.data});

  final _PipelineData data;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ProteierColors.card.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${data.title} — 네이티브 상세 화면 준비 중'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ProteierColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: ProteierColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(data.icon, color: ProteierColors.primary),
              ),
              const SizedBox(height: 16),
              Text(
                data.subtitle.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: ProteierColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                data.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: ProteierColors.foreground,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                data.description,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: ProteierColors.mutedForeground,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(color: ProteierColors.border, height: 1),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: data.features
                    .map(
                      (f) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: ProteierColors.secondary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          f,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: ProteierColors.foreground,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              const Text(
                '자세히 보기',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: ProteierColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AiExperimentPlanSection extends StatelessWidget {
  const _AiExperimentPlanSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        GalaxyS26.horizontalPadding,
        0,
        GalaxyS26.horizontalPadding,
        48,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              ProteierColors.card.withValues(alpha: 0.8),
              ProteierColors.secondary.withValues(alpha: 0.4),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ProteierColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI EXPERIMENT PLAN',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
                color: ProteierColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'AI 실험 계획 패널',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: ProteierColors.foreground,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Research Planning 단계에서 수립한 가설을 바탕으로 Wet-Dry 검증 로드맵을 자동 생성합니다.',
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: ProteierColors.mutedForeground,
              ),
            ),
            const SizedBox(height: 24),
            const _PlanStepRow(
              step: '01',
              title: '가설 정의',
              description: '타겟 단백질·돌연변이 후보·성공 지표 설정',
            ),
            const SizedBox(height: 12),
            const _PlanStepRow(
              step: '02',
              title: 'Dry Lab 시뮬레이션',
              description: '구조 예측·안정성 스코어링·후보 랭킹',
            ),
            const SizedBox(height: 12),
            const _PlanStepRow(
              step: '03',
              title: 'Wet Lab 프로토콜',
              description: 'Assay 설계·스크리닝 조건·QC 체크리스트',
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.playlist_add_check, size: 18),
              label: const Text('실험 계획서 생성'),
              style: OutlinedButton.styleFrom(
                foregroundColor: ProteierColors.primary,
                side: const BorderSide(color: ProteierColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanStepRow extends StatelessWidget {
  const _PlanStepRow({
    required this.step,
    required this.title,
    required this.description,
  });

  final String step;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ProteierColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            step,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: ProteierColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: ProteierColors.foreground,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 13,
                  color: ProteierColors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AchievementSection extends StatelessWidget {
  const _AchievementSection();

  static const _achievements = [
    'Computational prediction으로 주요 돌연변이 위치 식별',
    'High-throughput screening을 통한 신속한 검증',
    '열 안정성 2.5배 향상 달성',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        GalaxyS26.horizontalPadding,
        0,
        GalaxyS26.horizontalPadding,
        48,
      ),
      child: Column(
        children: [
          const Text(
            'FEATURED PIPELINE ACHIEVEMENT',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
              color: ProteierColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            '연구 성과 하이라이트',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: ProteierColors.foreground,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ProteierColors.card.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: ProteierColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: ProteierColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: ProteierColors.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: const Text(
                    'Latest Research',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: ProteierColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'AI-guided engineering of FAD-glucose dehydrogenase for enhanced stability',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    height: 1.35,
                    color: ProteierColors.foreground,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'PROTEIER 파이프라인을 통해 FAD-glucose dehydrogenase의 열 안정성을 '
                  '획기적으로 향상시켰습니다. AI 기반 설계와 실험적 검증의 '
                  '시너지를 통해 산업 응용에 적합한 효소 변이체를 개발했습니다.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: ProteierColors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 16),
                ..._achievements.map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          size: 20,
                          color: ProteierColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            a,
                            style: const TextStyle(
                              fontSize: 13,
                              color: ProteierColors.mutedForeground,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.15,
                  children: const [
                        _StatCard(
                          icon: Icons.trending_up,
                          value: '2.5x',
                          label: 'Stability Improvement',
                          description: '열 안정성 향상',
                        ),
                        _StatCard(
                          icon: Icons.thermostat_outlined,
                          value: '+15°C',
                          label: 'Tm Increase',
                          description: '용융 온도 상승',
                        ),
                        _StatCard(
                          icon: Icons.bolt_outlined,
                          value: '85%',
                          label: 'Prediction Accuracy',
                          description: 'AI 예측 정확도',
                        ),
                        _StatCard(
                          icon: Icons.check_circle_outline,
                          value: '12주',
                          label: 'Development Time',
                          description: '개발 소요 시간',
                        ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.description,
  });

  final IconData icon;
  final String value;
  final String label;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ProteierColors.secondary.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ProteierColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: ProteierColors.primary),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: ProteierColors.foreground,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: ProteierColors.mutedForeground,
            ),
          ),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: ProteierColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: ProteierColors.border.withValues(alpha: 0.6)),
        ),
        color: ProteierColors.card.withValues(alpha: 0.3),
      ),
      padding: const EdgeInsets.symmetric(
        vertical: 32,
        horizontal: GalaxyS26.horizontalPadding,
      ),
      child: Column(
        children: [
          const _ProteierLogo(),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 24,
            runSpacing: 12,
            children: [
              TextButton(onPressed: () {}, child: const Text('이용약관')),
              TextButton(onPressed: () {}, child: const Text('개인정보처리방침')),
              TextButton(onPressed: () {}, child: const Text('문의하기')),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            '© 2026 PROTEIER. All rights reserved.',
            style: TextStyle(
              fontSize: 13,
              color: ProteierColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
