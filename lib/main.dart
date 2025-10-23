import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'todo_service.dart';
import 'todo.dart';
import 'add_todo_dialog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Configure Email/Password provider for FirebaseUI
  FirebaseUIAuth.configureProviders([EmailAuthProvider()]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        StreamProvider<User?>(
          create: (_) => FirebaseAuth.instance.authStateChanges(),
          initialData: null,
        ),
        Provider<TodoService>(
          create: (_) => TodoService(FirebaseAuth.instance),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Firestore Todo',
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const Root(),
      ),
    );
  }
}

class Root extends StatelessWidget {
  const Root({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<User?>();
    if (user == null) {
      return SignInScreen(
        headerBuilder: (context, constraints, shrinkOffset) => const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Welcome to Firestore Todo',
            style: TextStyle(fontSize: 24),
          ),
        ),
      );
    }
    return const TodoHomePage();
  }
}

class TodoHomePage extends StatelessWidget {
  const TodoHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final service = context.read<TodoService>();

    return StreamBuilder<List<Todo>>(
      stream: service.WatchTodos(user.uid),
      builder: (context, snapshot) {
        final todos = snapshot.data ?? [];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Your Todos'),
            actions: [
              IconButton(
                tooltip: 'Sign out',
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                },
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: switch (snapshot.connectionState) {
            ConnectionState.waiting => const Center(
              child: CircularProgressIndicator(),
            ),
            _ =>
              todos.isEmpty
                  ? const Center(child: Text('No todos yet. Tap + to add one.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(8),
                      itemCount: todos.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final todo = todos[index];
                        return Dismissible(
                          key: ValueKey(todo.id),
                          background: Container(color: Colors.redAccent),
                          onDismissed: (_) =>
                              service.DeleteTodo(user.uid, todo.id),
                          child: CheckboxListTile(
                            value: todo.done,
                            title: Text(todo.title),
                            subtitle: Text(
                              todo.createdAt != null
                                  ? 'Created: ${todo.createdAt}'
                                  : 'Created: --',
                            ),
                            onChanged: (value) => service.setDone(
                              user.uid,
                              todo.id,
                              value ?? false,
                            ),
                          ),
                        );
                      },
                    ),
          },
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              final title = await showDialog<String?>(
                context: context,
                builder: (_) => const AddTodoDialog(),
              );
              if (title != null && title.trim().isNotEmpty) {
                await service.addTodo(user.uid, title.trim());
              }
            },
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
