import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user.dart';
import '../repositories/user_repository.dart';

class UserListPage extends StatefulWidget {
  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  late Future<List<User>> usersFuture;
  late UserProvider userProvider;

  @override
  void initState() {
    super.initState();
    usersFuture = _initAndLoad();
  }

  Future<List<User>> _initAndLoad() async {
    final dbDir = await getDatabasesPath();
    final path = join(dbDir, 'user.db');

    userProvider = UserProvider();
    await userProvider.open(path);

    // Seed si la table est vide
    final count = Sqflite.firstIntValue(
      await userProvider.db.rawQuery('SELECT COUNT(*) FROM user'),
    ) ??
        0;

    if (count == 0) {
      await userProvider.insert(User(lastname: 'Tristan', age: 21));
      await userProvider.insert(User(lastname: 'Théo', age: 24));
    }

    return userProvider.getAllUsers();
  }

  Future<void> _refresh() async {
    setState(() => usersFuture = userProvider.getAllUsers());
  }

  @override
  void dispose() {
    userProvider.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User List')),
      body: FutureBuilder<List<User>>(
        future: usersFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          final users = snap.data ?? [];
          if (users.isEmpty) return const Center(child: Text('No users found'));
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              itemCount: users.length,
              itemBuilder: (_, i) => ListTile(
                title: Text(users[i].lastname),
                subtitle: Text('Age: ${users[i].age}'),
              ),
            ),
          );
        },
      ),
    );
  }
}
