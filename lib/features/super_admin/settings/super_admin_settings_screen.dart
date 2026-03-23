import 'package:flutter/material.dart';
import '../shared/super_admin_layout.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/app_colors.dart';

class SuperAdminSettingsScreen extends StatelessWidget {
  const SuperAdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SuperAdminLayout(
      currentPath: '/super-admin/settings',
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('System Settings', style: AppTextStyles.h2),
            const SizedBox(height: 4),
            Text('Global configuration and platform-wide defaults', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 32),
            Expanded(
              child: ListView(
                children: [
                  _buildSettingsSection(
                    title: 'General Settings',
                    children: [
                      _buildSwitchTile('Maintenance Mode', 'Disable client access for all restaurants', false),
                      _buildSwitchTile('Force Update', 'Require users to update to latest version', true),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildSettingsSection(
                    title: 'Subscription Defaults',
                    children: [
                      _buildTextFiledTile('Trial Period (Days)', '14'),
                      _buildTextFiledTile('Default Currency', 'INR'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildSettingsSection(
                    title: 'Support & Contact',
                    children: [
                      _buildTextFiledTile('Support Email', 'support@simpliss.com'),
                      _buildTextFiledTile('Terms of Service URL', 'https://simpliss.com/terms'),
                    ],
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.platformAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Save Changes'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: AppColors.platformCardShadow, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.h3),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
      trailing: Switch(value: value, onChanged: (_) {}, activeColor: AppColors.platformAccent),
    );
  }

  Widget _buildTextFiledTile(String title, String initialValue) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: initialValue,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.platformBackground,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
