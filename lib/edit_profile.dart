import 'package:flutter/material.dart';
import 'package:assessment/auth/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>{
  final _studentIdController = TextEditingController();
  bool _isLoadingId = true;
  bool _isSaving = false;
  bool _loadFailed = false;
  String? _originalStudentId;

  @override
  void initState() {
    super.initState();
    _loadStudentId();
  }

  Future<void> _loadStudentId() async {
    try {
      // await Future.delayed(const Duration(milliseconds: 300));
      // throw Exception('Simulated loading failure');
      final studentId = await AuthService.instance.loadStudentId();

      if (!mounted) return;

      _originalStudentId = studentId ?? '';
      _studentIdController.text = studentId ?? '';
    } catch (e) {
      if (!mounted) return;

      _loadFailed = true;

      //Show error message after the screen finished rendering
      WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to load student ID'),
          ),
        );
      });

    } finally {
      if (mounted) {
        setState(() {
          _isLoadingId = false;
        });
      }
    }
  }

  Future<void> _saveChanges() async {

    if(_studentIdController.text.trim() == _originalStudentId) {

      Navigator.pop(context, 'unchanged');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await AuthService.instance.saveStudentId(_studentIdController.text);

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save student ID.'),
        ),
      );

    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _studentIdController,
              enabled: !_isLoadingId && !_isSaving,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Student ID',
              ),
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: (_isLoadingId || _isSaving || _loadFailed) ? null : _saveChanges,
              child: Text(_isSaving ? 'Saving...' : 'Save changes'),
            ),

            const SizedBox(height: 16),

            
            OutlinedButton(
              onPressed: _isSaving ? null : () {
                Navigator.pop(context);
              },
              child: Text('Cancel'),
            ),

          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _studentIdController.dispose();
    super.dispose();
  }
}