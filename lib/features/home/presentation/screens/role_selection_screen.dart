import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccione su Rol'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.go('/login'),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.oxfordBlue, AppTheme.spaceCadet],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            const SizedBox(height: 20),
            _RoleCard(
              title: 'AYUDANTE',
              icon: Icons.table_restaurant,
              color: Colors.orange.shade400,
              onTap: () => context.push('/orders'), // Route to be created
            ),
            const SizedBox(height: 20),
            _RoleCard(
              title: 'COCINERO',
              icon: Icons.kitchen,
              color: Colors.red.shade400,
              onTap: () => context.push('/kitchen'), // Route to be created
            ),
            const SizedBox(height: 20),
            _RoleCard(
              title: 'ADMINISTRADOR',
              icon: Icons.admin_panel_settings,
              color: Colors.blue.shade400,
              onTap: () => context.push('/admin-daily'), // Route to be created
            ),
            const SizedBox(height: 60),
            const Divider(color: Colors.white24),
            const SizedBox(height: 20),
            _RoleCard(
              title: 'ADMIN GENERAL',
              subtitle: 'Control Total del Sistema',
              icon: Icons.security,
              color: Colors.deepPurple.shade400,
              isSpecial: true,
              onTap: () =>
                  context.push('/admin-general'), // Route to be created
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool isSpecial;

  const _RoleCard({
    required this.title,
    this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.isSpecial = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: isSpecial ? 12 : 4,
      shadowColor: isSpecial ? color.withOpacity(0.5) : Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: isSpecial ? BorderSide(color: color, width: 2) : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 120,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [
                color.withOpacity(0.2),
                color.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 40, color: color),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                      ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios,
                  color: Colors.white.withOpacity(0.5)),
            ],
          ),
        ),
      ),
    );
  }
}
