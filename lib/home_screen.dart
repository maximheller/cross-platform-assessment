import 'package:flutter/material.dart';
import 'package:assessment/auth/auth_service.dart';
import 'package:flutter/foundation.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/settings'),
            icon: Icon(Icons.settings),
            tooltip: 'Settings',
            ),
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/account');
            },
            icon: Icon(Icons.account_circle_outlined),
            //tooltip showes "details" of what the button does when the user holds the button on mobile
            tooltip: 'Profile',
            ),
        ],

      ),


      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          children: [
            const Text('Text'),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/static_data');
              },
              child: const Text('View Static Room Bookings')
            ),

            ElevatedButton(
              onPressed: () async {
                if (AuthService.instance.currentUser == null) {
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Log in first'),
                      content: const Text('Please log in to view API bookings.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            Navigator.pushNamed(context, '/account');
                          },
                          child: const Text('Take me to login'),
                        ),
                      ],
                    ),
                  );
                  return;
                }

                final userId = AuthService.instance.currentUser!.uid;
                String? studentId;

                try {
                  studentId = await AuthService.instance.loadStudentId();
                } catch (e) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Unable to check student ID. Please try again.'),
                    ),
                  );
                  return;
                }

                if (!context.mounted) return;
                
                //Return if the user changed while loading
                if (AuthService.instance.currentUser?.uid != userId) return;

                if (studentId == null || studentId.trim().isEmpty) {
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Add a student ID'),
                      content: const Text(
                        'Please add a student ID to your profile to view API bookings.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            Navigator.pushNamed(context, '/account');
                          },
                          child: const Text('Take me to profile'),
                        ),
                      ],
                    ),
                  );
                  return;
                }

                Navigator.pushNamed(context, '/api_bookings');
              },
              child: const Text('View API Room Bookings'),
            ),

            // Button for testing direct API bookings navigation (not needing login or student Id)
            if (kDebugMode)
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/api_bookings');
                },
                child: const Text('View API Room Bookings (bypass)')
              ),


          ],
        ),
      ),


    );
  }
}
