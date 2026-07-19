import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../viewmodels/export_viewmodel.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exportState = ref.watch(exportNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 12),
          AppCard(
            onTap: () => context.push('/profile'),
            child: const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(backgroundColor: AppColors.primary, child: Icon(Icons.person, color: Colors.white)),
              title: Text('User Profile'),
              subtitle: Text('Set your goals and units'),
              trailing: Icon(Icons.chevron_right),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Data Management', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 12),
          AppCard(
            onTap: () {
              ref.read(exportNotifierProvider.notifier).exportWorkoutsToCSV();
            },
            child: const Row(
              children: [
                Icon(Icons.file_download, color: AppColors.secondary),
                SizedBox(width: 16),
                Text('Export Data (CSV)'),
                Spacer(),
                Icon(Icons.chevron_right),
              ],
            ),
          ),
          if (exportState is AsyncLoading)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (exportState is AsyncData && exportState.value != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text('Exported to: ${exportState.value}', style: const TextStyle(color: AppColors.secondary, fontSize: 12)),
            ),
          const SizedBox(height: 24),
          const Text('App Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 12),
          AppCard(
            child: const Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Version'),
                  trailing: Text('1.0.0'),
                ),
                Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Privacy Policy'),
                  trailing: Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
