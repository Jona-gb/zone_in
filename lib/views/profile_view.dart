import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/movie_controller.dart';
import '../controllers/auth_controller.dart';
import 'watchlist_view.dart';
import 'login_view.dart';

class ProfileView extends GetView<MovieController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: const Color(0xFF0F0E13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text("Profile", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 10),
            _buildUserHeader(authController),
            const SizedBox(height: 30),
            _buildCollectionSection(),
            const SizedBox(height: 20),
            _buildSettingsSection(authController),
            const SizedBox(height: 40),
            _buildBranding(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildUserHeader(AuthController authController) {
    return Center(
      child: Column(
        children: [
          Obx(() => Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: authController.isLoggedIn ? Colors.greenAccent : Colors.redAccent,
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: const Color(0xFF1A191F),
              child: Icon(
                authController.isLoggedIn ? Icons.verified_user_outlined : Icons.person,
                size: 50,
                color: Colors.white70,
              ),
            ),
          )),
          const SizedBox(height: 15),
          Obx(() => Text(
                controller.userName.value,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              )),
          const SizedBox(height: 5),
          Obx(() {
            if (authController.isLoggedIn) {
              return Text(
                authController.user.value?.email ?? "",
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              );
            }
            return GestureDetector(
              onTap: _showEditProfileDialog,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "Edit Profile",
                  style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCollectionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Personal Collection"),
        _buildMenuItem(
          icon: Icons.bookmark_outline,
          title: "My Watchlist",
          subtitle: "Movies you saved for later",
          onTap: () => Get.to(() => const WatchlistView()),
        ),
        _buildMenuItem(
          icon: Icons.history,
          title: "Watch History",
          subtitle: "Continue where you left off",
          onTap: () => controller.changeNavIndex(0),
        ),
      ],
    );
  }

  Widget _buildSettingsSection(AuthController authController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("App Settings"),
        _buildMenuItem(
          icon: Icons.data_usage,
          title: "Data Saver Mode",
          subtitle: "Stream at lower resolution",
          trailing: Switch(
            value: false,
            onChanged: (val) {
              Get.snackbar("Info", "Data Saver Mode will be available in the next update!");
            },
            activeThumbColor: Colors.redAccent,
          ),
        ),
        Obx(() {
          if (authController.isLoggedIn) {
            return _buildMenuItem(
              icon: Icons.logout,
              title: "Sign Out",
              subtitle: "Sign out of your cloud account",
              onTap: () => authController.signOut(),
              color: Colors.redAccent,
            );
          } else {
            return _buildMenuItem(
              icon: Icons.login,
              title: "Sign In",
              subtitle: "Sync your data to the cloud",
              onTap: () => Get.to(() => const LoginView()),
              color: Colors.greenAccent,
            );
          }
        }),
        _buildMenuItem(
          icon: Icons.delete_outline,
          title: "Clear All Data",
          subtitle: "Wipe history and watchlist",
          onTap: _showResetDialog,
          color: Colors.redAccent,
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(color: Colors.grey[600], fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Widget? trailing,
    Color? color,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (color ?? Colors.white).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color ?? Colors.white70, size: 22),
      ),
      title: Text(title, style: TextStyle(color: color ?? Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)) : null,
      trailing: trailing ?? const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
    );
  }

  Widget _buildBranding() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Powered by TMDB",
              style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Text(
          "ZONE IN VERSION 1.0.0",
          style: TextStyle(color: Colors.grey[800], fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
      ],
    );
  }

  void _showEditProfileDialog() {
    final textController = TextEditingController(text: controller.userName.value);
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1A191F),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Edit Profile Name", style: TextStyle(color: Colors.white, fontSize: 18)),
        content: TextField(
          controller: textController,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Enter your name",
            hintStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: Colors.black.withValues(alpha: 0.3),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Cancel", style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () {
              if (textController.text.trim().isNotEmpty) {
                controller.updateProfile(textController.text.trim(), 0);
                Get.back();
              }
            },
            child: const Text("Save", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showResetDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1A191F),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Clear All Data?", style: TextStyle(color: Colors.white)),
        content: const Text(
          "This will permanently delete your watchlist, history, and preferences. This action cannot be undone.",
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Cancel", style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () {
              controller.resetApp();
              Get.back();
            },
            child: const Text("Clear All", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
