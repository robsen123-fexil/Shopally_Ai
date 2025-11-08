import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_index < 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      // Mark onboarding as seen and navigate
      SharedPreferences.getInstance().then((prefs) async {
        await prefs.setBool('seen_onboardings', true);
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed('/chat');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const bg = Colors.black;
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                children: const [_WelcomePage(), _FeaturesPage()],
              ),
            ),
            const SizedBox(height: 12),
            // Page indicator + button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  // Dots
                  Row(
                    children: List.generate(
                      2,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(right: 8),
                        height: 8,
                        width: _index == i ? 20 : 8,
                        decoration: BoxDecoration(
                          color: _index == i ? Colors.white : Colors.white24,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _goNext,
                    child: Text(
                      _index == 1 ? 'Get Started' : 'Next',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Replace with your asset if available
          Container(
            height: 96,
            width: 96,
            decoration: BoxDecoration(
              color: Colors.yellow ,  // purple-ish
              borderRadius: BorderRadius.circular(94),
              image: DecorationImage(image: AssetImage('assets/icon/logo.jpg')
            ),
          
          )),
          const SizedBox(height: 24),
          const Text(
            'Welcome to ShopAlly',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your intelligent shopping companion\npowered by AI',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _FeaturesPage extends StatelessWidget {
  const _FeaturesPage();

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: screenHeight * 0.2),
          const Text(
            'Features',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height:30) ,
          const _FeatureCard(
            color: Color(0xFF1E2430),
            leadingColor: Colors.yellow , 
            title: 'Chat with AI',
            subtitle:
                "Simply ask our AI assistant to find exactly what you're looking for",
            icon: Icons.chat_bubble_rounded,
          ),
          const SizedBox(height: 12),
          const _FeatureCard(
            color: Color(0xFF1E2430),
            leadingColor: Colors.yellow,
           title: 'Compare Product You Choose',

            subtitle:
                'Compare products side by side and get intelligent recommendations before saving',
            icon: Icons.auto_awesome_mosaic_rounded,
          ),
          const SizedBox(height: 12),
          const _FeatureCard(
            color: Color(0xFF1E2430),
            leadingColor: Colors.yellow,
            title: 'Save Your Own Chosen Product',
            subtitle:
                'Organize and revisit your chosen products easily, and check updates with a single refresh tap. ',
            icon: Icons.bookmark,

          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final Color color;
  final Color leadingColor;
  final String title;
  final String subtitle;
  final IconData icon;

  const _FeatureCard({
    required this.color,
    required this.leadingColor,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12)],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: leadingColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: const Color.fromARGB(255, 20, 20, 20)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.3,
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
