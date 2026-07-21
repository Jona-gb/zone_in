import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/movie_controller.dart';
import 'watchlist_view.dart';

class ProfileView extends GetView<MovieController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Profile", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildUserHeader(),
            const SizedBox(height: 30),
            _buildSectionTitle("Personal Collection"),
            _buildMenuItem(
              icon: Icons.bookmark_outline,
              title: "My Watchlist",
              onTap: () => Get.to(() => const WatchlistView()),
            ),
            _buildMenuItem(
              icon: Icons.history,
              title: "Watch History",
              onTap: () => controller.changeNavIndex(0), // Placeholder logic for now
            ),
            const SizedBox(height: 20),
            _buildSectionTitle("App Settings"),
            _buildMenuItem(
              icon: Icons.data_usage,
              title: "Data Saver Mode",
              trailing: Switch(
                value: false, // Concept only
                onChanged: (val) {
                  Get.snackbar("Info", "Data Saver Mode will be available in the next update!");
                },
                activeColor: Colors.redAccent,
              ),
            ),
            _buildMenuItem(
              icon: Icons.delete_outline,
              title: "Clear All Data",
              onTap: _showResetDialog,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 30),
            _buildBranding(),
          ],
        ),
      ),
    );
  }

  Widget _buildUserHeader() {
    return Center(
      child: Column(
        children: [
          const CircleAvatar(
            radius: 50,
            backgroundColor: Color(0xFF1A191F),
            child: Icon(Icons.person, size: 50, color: Colors.redAccent),
          ),
          const SizedBox(height: 15),
          Obx(() => Text(
            controller.userName.value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          )),
          const SizedBox(height: 5),
          GestureDetector(
            onTap: _showEditProfileDialog,
            child: const Text(
              "Edit Profile",
              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(color: Colors.grey[500], fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
    Widget? trailing,
    Color? color,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color ?? Colors.white70),
      title: Text(title, style: TextStyle(color: color ?? Colors.white)),
      trailing: trailing ?? const Icon(Icons.chevron_right, color: Colors.grey),
    );
  }

  Widget _buildBranding() {
    return Column(
      children: [
        const Opacity(
          opacity: 0.5,
          child: Text(
            "Powered by TMDB",
            style: TextStyle(fontSize: 12),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          "Version 1.0.0",
          style: TextStyle(color: Colors.grey[800], fontSize: 10),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  void _showEditProfileDialog() {
    final textController = TextEditingController(text: controller.userName.value);
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1A191F),
        title: const Text("Edit Profile"),
        content: TextField(
          controller: textController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Enter your name",
            hintStyle: TextStyle(color: Colors.grey),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              controller.updateProfile(textController.text, 0);
              Get.back();
            },
            child: const Text("Save", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _showResetDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1A191F),
        title: const Text("Clear Data?"),
        content: const Text("This will permanently delete your watchlist and history."),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              controller.resetApp();
              Get.back();
            },
            child: const Text("Reset", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
