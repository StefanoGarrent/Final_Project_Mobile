import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth_provider.dart';
import '../views/main_shell.dart';
import '../views/login_page.dart';
import 'notification_service.dart'; 

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<void> _initializeFuture;

  @override
  void initState() {
    super.initState();
    _initializeFuture = _initializeServices(); 
  }
  
  Future<void> _initializeServices() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    await Future.wait([
      authProvider.loadUserSession(), 
      NotificationService().initialize(), 
    ]);
  }
  
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      
      future: _initializeFuture, 
      builder: (context, snapshot) {
        
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        return Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            if (authProvider.isLoggedIn) {
              return const MainShell(); 
            } else {
              return const LoginPage(); 
            }
          },
        );
      },
    );
  }
}