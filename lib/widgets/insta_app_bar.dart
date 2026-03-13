import 'package:flutter/material.dart';

class InstaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onMessagesPressed;
  final VoidCallback onNotificationsPressed;

  const InstaAppBar({
    super.key,
    required this.onMessagesPressed,
    required this.onNotificationsPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.black,
      elevation: 0.5,
      surfaceTintColor: Colors.transparent,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: IconButton(
          icon: const Icon(Icons.add, color: Colors.white, size: 28),
          onPressed: () {},
        ),
      ),
      leadingWidth: 56,
      title: const Text(
        'Instagram',
        style: TextStyle(
          color: Colors.white,
          fontSize: 32,
          fontWeight: FontWeight.w300,
          fontFamily: 'Billabong', // Instagram font, fallback to serif
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.favorite_border, color: Colors.white, size: 26),
          onPressed: onNotificationsPressed,
        ),
        IconButton(
          icon: const Icon(Icons.send_outlined, color: Colors.white, size: 26),
          onPressed: onMessagesPressed,
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}
