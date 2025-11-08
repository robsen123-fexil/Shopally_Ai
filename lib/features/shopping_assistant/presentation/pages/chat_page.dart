import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:shopallymobile/features/auth_feature/domain/repositories/user_repo.dart';
import 'package:shopallymobile/features/auth_feature/presentation/pages/profilepage.dart';
import 'package:shopallymobile/features/comparing/presentation/pages/products_for_comparing.dart';
import 'package:shopallymobile/features/saveditem/presentation/pages/savedpage.dart';
import 'package:shopallymobile/features/chat_history/presentation/pages/history_page.dart';
import './home_chat_page.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.userRepository, required this.isDark, required this.onDarkChanged});

  final UserRepository userRepository;
  final bool isDark;
  final ValueChanged<bool> onDarkChanged;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final iconColor = Theme.of(context).textTheme.bodyLarge?.color;
    final navItems = <Widget>[
      Icon(Icons.search, size: 30, color: iconColor),
       Icon(Icons.history, size: 30, color: iconColor),
      Icon(Icons.favorite_border, size: 30, color: iconColor),

      Icon(Icons.swap_horiz, size: 30, color: iconColor),
      Icon(Icons.person_outline, size: 30, color: iconColor),

    ];
    // Build pages using current props so ProfilePage sees the latest theme and callbacks
    // Order must match navItems: Search, History, Favorites, Compare, Profile
    final pages = <Widget>[
      const HomeChatPage(),
      HistoryPage(),
      const Savedpage(),
      const ProductsForComparing(),
      ProfilePage(
        userRepository: widget.userRepository,
        isDark: widget.isDark,
        onDarkChanged: widget.onDarkChanged,
      ),
    ];
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: pages[_currentIndex],
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.transparent,
        color: Theme.of(context).cardColor,
        buttonBackgroundColor: Theme.of(context).cardColor,
        height: 60.0,
        items: navItems,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
