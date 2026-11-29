import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/screens/achievement_form.dart';
import 'package:myportofolio_mobile/screens/achievement_list_screen.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

/// Navigation drawer: home, public lists, protected add forms, and
/// login/logout depending on the session.
class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  /// Closes the drawer, optionally asks for login, then pushes [builder].
  Future<void> _open(
    BuildContext context,
    WidgetBuilder builder, {
    bool requiresAuth = false,
  }) async {
    final navigator = Navigator.of(context);
    navigator.pop();
    if (requiresAuth && !await ensureLoggedIn(navigator.context)) return;
    await navigator.push(MaterialPageRoute<void>(builder: builder));
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;

    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Portfolio',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Explore personal projects and experiences!',
                  style: TextStyle(fontSize: 15, color: Colors.white),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Home'),
            onTap: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => MyHomePage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: const Text('Projects'),
            onTap: () => _open(context, (_) => const ProjectListScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.work_outline),
            title: const Text('Experiences'),
            onTap: () => _open(context, (_) => const ExperienceListScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.emoji_events_outlined),
            title: const Text('Achievements'),
            onTap: () => _open(context, (_) => const AchievementListScreen()),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Add Project'),
            onTap: () => _open(
              context,
              (_) => const ProjectFormPage(),
              requiresAuth: true,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.add_box_outlined),
            title: const Text('Add Experience'),
            onTap: () => _open(
              context,
              (_) => const ExperienceFormPage(),
              requiresAuth: true,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.military_tech_outlined),
            title: const Text('Add Achievement'),
            onTap: () => _open(
              context,
              (_) => const AchievementFormPage(),
              requiresAuth: true,
            ),
          ),
          const Divider(),
          if (isLoggedIn)
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                final auth = context.read<AuthState>();
                navigator.pop();
                await auth.logout();
                messenger.showSnackBar(
                  const SnackBar(content: Text('You have been logged out.')),
                );
              },
            )
          else
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Login'),
              onTap: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                ensureLoggedIn(navigator.context);
              },
            ),
        ],
      ),
    );
  }
}
