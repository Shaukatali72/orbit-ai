import 'package:flutter/material.dart';
import 'package:orbit_ai/config/app_theme.dart';
import 'package:orbit_ai/features/chat/views/chat_page.dart';
import 'package:orbit_ai/features/workspace/workspace_pages.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _documents = <WorkspaceDocument>[];
  final _tasks = <WorkspaceTask>[];
  void _openChat(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const ChatPage()),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Row(
        children: [
          Icon(Icons.blur_circular, color: AppTheme.accent, size: 32),
          SizedBox(width: 8),
          Text('Orbit AI', style: TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: FilledButton.icon(
            onPressed: () => _openChat(context),
            icon: const Icon(Icons.add),
            label: const Text('Chat'),
          ),
        ),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [Color(0xff34204f), AppTheme.background],
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.auto_awesome, color: AppTheme.accent, size: 40),
                    SizedBox(height: 20),
                    Text(
                      'What are we working on today?',
                      style: TextStyle(
                        fontSize: 29,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text('Your personal AI workspace.'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Workspace',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              _FeatureTile(
                icon: Icons.chat_bubble_outline,
                title: 'AI Chat',
                description: 'Ask, analyze and create',
                onTap: () => _openChat(context),
              ),
              const SizedBox(height: 12),
              _FeatureTile(
                icon: Icons.description_outlined,
                title: 'Documents',
                description: 'Text library and document Q&A',
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => DocumentLibrary(documents: _documents),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.mic_none,
                title: 'Voice assistant',
                description: 'Planned • voice input',
              ),
              const SizedBox(height: 12),
              _FeatureTile(
                icon: Icons.task_alt,
                title: 'AI Tasks',
                description: 'Actionable checklists',
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(builder: (_) => TasksPage(tasks: _tasks)),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.description,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    color: AppTheme.panel,
    margin: EdgeInsets.zero,
    child: ListTile(
      contentPadding: const EdgeInsets.all(16),
      leading: Icon(icon, size: 30, color: AppTheme.accent),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(description),
      ),
      trailing: Icon(onTap == null ? Icons.schedule : Icons.arrow_forward),
      onTap: onTap,
    ),
  );
}
