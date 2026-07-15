import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/movie_controller.dart';
import 'home_view.dart';
import 'search_view.dart';

class MainWrapperView extends GetView<MovieController> {
  const MainWrapperView({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      const HomeView(),
      const SearchView(),
      const Center(child: Text("Favorites (Coming Soon)")),
      const Center(child: Text("Profile (Coming Soon)")),
    ];

    return Scaffold(
      body: Obx(() => IndexedStack(
            index: controller.currentNavIndex.value,
            children: screens,
          )),
      bottomNavigationBar: Obx(() => BottomNavigationBar(
            currentIndex: controller.currentNavIndex.value,
            onTap: (index) => controller.changeNavIndex(index),
            backgroundColor: const Color(0xFF0F0E13),
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.redAccent,
            unselectedItemColor: Colors.grey,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
              BottomNavigationBarItem(icon: Icon(Icons.search), label: "Search"),
              BottomNavigationBarItem(icon: Icon(Icons.favorite_outline), label: "Fav"),
              BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Profile"),
            ],
          )),
    );
  }
}
