import 'package:flutter/material.dart';

import '../application/auth_use_cases.dart';

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({required this.dashboard, super.key});
  final AdminDashboardUseCase dashboard;

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  late Future<List<Map<String, dynamic>>> _users;
  void _reload() {
    _users = widget.dashboard.users();
  }

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _toggle(Map<String, dynamic> user) async {
    final currentlyBlocked = user['isBlocked'] == true;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          currentlyBlocked ? 'Desbloquear usuario' : 'Bloquear usuario',
        ),
        content: Text(
          currentlyBlocked
              ? '¿Permitir que ${user['name']} vuelva a iniciar sesión?'
              : '¿Impedir que ${user['name']} vuelva a iniciar sesión?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(currentlyBlocked ? 'Desbloquear' : 'Bloquear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.dashboard.setBlocked(user['id'] as int, !currentlyBlocked);
      if (!mounted) return;
      setState(_reload);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            currentlyBlocked ? 'Usuario desbloqueado.' : 'Usuario bloqueado.',
          ),
        ),
      );
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Administrar usuarios'),
      actions: [
        IconButton(
          onPressed: () => setState(_reload),
          icon: const Icon(Icons.refresh),
          tooltip: 'Actualizar',
        ),
      ],
    ),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: _users,
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('${snapshot.error}', textAlign: TextAlign.center),
            ),
          );
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            for (final user in snapshot.data!)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(
                      user['isBlocked'] == true
                          ? Icons.person_off_outlined
                          : Icons.person_outline,
                    ),
                  ),
                  title: Text('${user['name']}'),
                  subtitle: Text('${user['email']}'),
                  trailing: FilledButton.tonal(
                    onPressed: () => _toggle(user),
                    child: Text(
                      user['isBlocked'] == true ? 'Desbloquear' : 'Bloquear',
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
