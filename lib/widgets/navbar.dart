import 'package:flutter/material.dart';

class CustomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const CustomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        canvasColor: Colors.black,
      ),
      child: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/icons/home.png',
              color: selectedIndex == 0 ? Colors.white : Colors.grey,
              width: 22,
              height: 22,
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/icons/reels.png',
              color: selectedIndex == 1 ? Colors.white : Colors.grey,
              width: 22,
              height: 22,
            ),
            label: 'Reels',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/icons/message.png',
              color: selectedIndex == 2 ? Colors.white : Colors.grey,
              width: 22,
              height: 22,
            ),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/icons/search.png',
              color: selectedIndex == 3 ? Colors.white : Colors.grey,
              width: 22,
              height: 22,
            ),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: selectedIndex == 4
                    ? Border.all(color: Colors.white, width: 2)
                    : null,
                image: const DecorationImage(
                  image: NetworkImage('https://i.pravatar.cc/150?img=0'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
