import 'package:assessment/auth/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:assessment/edit_profile.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.title});

  final String title;

  @override
  ProfileScreenTab createState() => ProfileScreenTab();
}

class ProfileScreenTab extends State<ProfileScreen> {
  //late means the variable will receive its value later
  late final Stream<String?> _studentIdStream;
  @override
  void initState() {
    super.initState();
    _studentIdStream = AuthService.instance.watchStudentId();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          children: [
            Text('Welcome, ${user?.email ?? 'User'}'),

            const SizedBox(height: 16),
            const Text('Student ID'),

            StreamBuilder<String?>(
              stream: _studentIdStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }

                if (snapshot.hasError) {
                  return const Text('Unable to load student ID');
                }

                //display 'Not added' if snapshot.data is null
                return Text(snapshot.data ?? 'Not added');
              },
            ),
            
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                final result = await Navigator.push<String>(
                  context,
                  MaterialPageRoute<String>(
                    builder: (context) => const EditProfileScreen(),
                  ),
                );

                if (!context.mounted) return;

                if (result == 'unchanged') {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Student ID did not change'),
                    ),
                  );
                }
              },
              child: const Text('Edit profile'),
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: () async {
                await AuthService.instance.signOut();
              },
              child: const Text('Logout'),
            ),

          ],
        ),
      )
    );
  }
}
