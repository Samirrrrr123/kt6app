import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kt6app/services/auth_service.dart';
import 'package:kt6app/screens/login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _tasks = [
    'Изучить Flutter',
    'Сдать лабораторную',
    'Подготовиться к экзамену',
  ];
  final _taskController = TextEditingController();
  final _authService = AuthService();

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  void _addTask() {
    final text = _taskController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _tasks.add(text);
      _taskController.clear();
    });
  }

  void _removeTask(int index) {
    setState(() => _tasks.removeAt(index));
  }

  void _openLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Future<void> _logout() async {
    await _authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        final user = snapshot.data;
        final isLoggedIn = user != null;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Список задач'),
            actions: [
              if (isLoggedIn)
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: _logout,
                  tooltip: 'Выйти',
                )
              else
                TextButton(
                  onPressed: _openLogin,
                  child: const Text('Войти'),
                ),
            ],
          ),
          body: Column(
            children: [
              if (!isLoggedIn)
                Container(
                  width: double.infinity,
                  color: Colors.orange.shade100,
                  padding: const EdgeInsets.all(12),
                  child: const Text(
                    'Гостевой режим: можно смотреть задачи. '
                    'Войдите, чтобы добавлять и удалять.',
                    textAlign: TextAlign.center,
                  ),
                ),
              if (isLoggedIn)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _taskController,
                          decoration: const InputDecoration(
                            hintText: 'Новая задача',
                            border: OutlineInputBorder(),
                          ),
                          onSubmitted: (_) => _addTask(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _addTask,
                        icon: const Icon(Icons.add_circle),
                        iconSize: 40,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _tasks.isEmpty
                    ? const Center(child: Text('Список пуст'))
                    : ListView.builder(
                        itemCount: _tasks.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            leading: CircleAvatar(
                              child: Text('${index + 1}'),
                            ),
                            title: Text(_tasks[index]),
                            trailing: isLoggedIn
                                ? IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () => _removeTask(index),
                                  )
                                : const Icon(
                                    Icons.lock,
                                    color: Colors.grey,
                                  ),
                          );
                        },
                      ),
              ),
              if (isLoggedIn)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    'Вы вошли как: ${user.email}',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
