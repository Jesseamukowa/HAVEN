import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';

class CounselorSessionsScreen extends StatelessWidget {
  final UserModel user;

  const CounselorSessionsScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sessions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () {
              // TODO: Show filter options
            },
          ),
        ],
      ),
      body: DefaultTabController(
        length: 4,
        child: Column(
          children: [
            const TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: 'Today'),
                Tab(text: 'Upcoming'),
                Tab(text: 'Pending'),
                Tab(text: 'Completed'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildEmptyState(
                    context,
                    Icons.event_available_rounded,
                    'No Sessions Today',
                    'Your sessions for today will appear here',
                  ),
                  _buildEmptyState(
                    context,
                    Icons.event_rounded,
                    'No Upcoming Sessions',
                    'Scheduled sessions will appear here',
                  ),
                  _buildEmptyState(
                    context,
                    Icons.pending_actions_rounded,
                    'No Pending Requests',
                    'Session requests from students will appear here',
                  ),
                  _buildEmptyState(
                    context,
                    Icons.check_circle_rounded,
                    'No Completed Sessions',
                    'Your completed sessions will appear here',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(
      BuildContext context,
      IconData icon,
      String title,
      String subtitle,
      ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: AppTheme.primaryBlue.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
