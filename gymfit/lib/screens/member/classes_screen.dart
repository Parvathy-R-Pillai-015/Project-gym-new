import 'package:flutter/material.dart';
import 'package:gymfit/config/theme_config.dart';
import 'package:gymfit/screens/member/subscription_plans_screen.dart';
import 'package:provider/provider.dart';
import 'package:gymfit/providers/auth_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ClassesScreen extends StatefulWidget {
  const ClassesScreen({super.key});

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen> {
  bool _isLoading = true;
  bool _canAccessPremium = true;
  List<Map<String, dynamic>> _warmUpWorkouts = [];
  List<Map<String, dynamic>> _fullBodyWorkouts = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = await authProvider.getToken();
      
      print('🎥 Fetching workout videos from API...');
      print('🔑 Token: ${token?.substring(0, 20)}...');
      
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/workout-videos/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('📡 Response status: ${response.statusCode}');
      print('📦 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _warmUpWorkouts = List<Map<String, dynamic>>.from(data['warm_up_workouts'] ?? []);
          _fullBodyWorkouts = List<Map<String, dynamic>>.from(data['full_body_workouts'] ?? []);
          _canAccessPremium = data['can_access_premium'] ?? false;
          _isLoading = false;
        });
        print('✅ Loaded ${_warmUpWorkouts.length} warm-up and ${_fullBodyWorkouts.length} full-body videos');
      } else {
        setState(() {
          _errorMessage = 'Failed to load workout videos (Status: ${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Error loading videos: $e');
      setState(() {
        _errorMessage = 'Error loading videos: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('More Workout Journey')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    
    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('More Workout Journey')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 60, color: Colors.red),
              SizedBox(height: 16),
              Text(_errorMessage!, style: TextStyle(color: Colors.red)),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadData,
                child: Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('More Workout Journey'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Warm Up Section
            _buildSectionHeader('Warm Up Workouts', Icons.fitness_center, ThemeConfig.warningColor),
            const SizedBox(height: 12),
            ..._warmUpWorkouts.map((workout) => _buildWorkoutCard(workout, context)),
            
            const SizedBox(height: 32),
            
            // Full Body Section
            _buildSectionHeader('Full Body Workouts', Icons.spa, ThemeConfig.primaryColor),
            const SizedBox(height: 12),
            ..._fullBodyWorkouts.map((workout) => _buildWorkoutCard(workout, context)),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
  
  Widget _buildWorkoutCard(Map<String, dynamic> workout, BuildContext context) {
    final isLocked = workout['is_locked'] == true;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: isLocked 
              ? Colors.grey.withOpacity(0.3)
              : ThemeConfig.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isLocked ? Icons.lock_outline : Icons.play_circle_outline,
            color: isLocked ? Colors.grey : ThemeConfig.primaryColor,
            size: 32,
          ),
        ),
        title: Text(
          workout['name']!,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: isLocked ? Colors.grey : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Duration: ${workout['duration']}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            if (isLocked) ...[
              const SizedBox(height: 4),
              Text(
                'Subscribe to unlock',
                style: TextStyle(
                  color: ThemeConfig.primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        trailing: Icon(
          isLocked ? Icons.lock : Icons.chevron_right,
          color: isLocked ? Colors.grey : null,
        ),
        onTap: () {
          if (isLocked) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SubscriptionPlansScreen(),
              ),
            );
          } else {
            _showVideoPlayer(context, workout['name']!, workout['video_url']!);
          }
        },
      ),
    );
  }
  
  void _showVideoPlayer(BuildContext context, String workoutName, String videoUrl) async {
    // Launch the YouTube video in a new tab/window
    final Uri url = Uri.parse(videoUrl);
    
    if (await canLaunchUrl(url)) {
      await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
    } else {
      // Show error dialog if URL can't be opened
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Error'),
            content: const Text('Could not open video. Please try again.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }
}
