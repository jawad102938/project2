import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'auth/login_screen.dart';
import 'auth/patient_register_screen.dart';
import 'auth/doctor_register_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary,
              AppColors.primary.withOpacity(0.8),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo and Title
                      const Icon(
                        Icons.local_hospital,
                        size: 80,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Mediconnect',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Your Complete Telemedicine Platform',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white70,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 48),

                      // Role Selection Cards
                      LayoutBuilder(
                        builder: (context, constraints) {
                          // Responsive layout
                          if (constraints.maxWidth > 900) {
                            // Desktop - 4 columns
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(child: _buildRoleCard(context, UserRole.patient)),
                                const SizedBox(width: 16),
                                Expanded(child: _buildRoleCard(context, UserRole.doctor)),
                                const SizedBox(width: 16),
                                Expanded(child: _buildRoleCard(context, UserRole.admin)),
                                const SizedBox(width: 16),
                                Expanded(child: _buildRoleCard(context, UserRole.alamgir)),
                              ],
                            );
                          } else if (constraints.maxWidth > 600) {
                            // Tablet - 2 columns
                            return Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: _buildRoleCard(context, UserRole.patient)),
                                    const SizedBox(width: 16),
                                    Expanded(child: _buildRoleCard(context, UserRole.doctor)),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(child: _buildRoleCard(context, UserRole.admin)),
                                    const SizedBox(width: 16),
                                    Expanded(child: _buildRoleCard(context, UserRole.alamgir)),
                                  ],
                                ),
                              ],
                            );
                          } else {
                            // Mobile - 1 column
                            return Column(
                              children: [
                                _buildRoleCard(context, UserRole.patient),
                                const SizedBox(height: 16),
                                _buildRoleCard(context, UserRole.doctor),
                                const SizedBox(height: 16),
                                _buildRoleCard(context, UserRole.admin),
                                const SizedBox(height: 16),
                                _buildRoleCard(context, UserRole.alamgir),
                              ],
                            );
                          }
                        },
                      ),

                      const SizedBox(height: 32),

                      // Additional Info
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          '✓ Secure & HIPAA Compliant  •  ✓ 24/7 Healthcare Access  •  ✓ Easy to Use',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(BuildContext context, UserRole role) {
    final roleInfo = _getRoleInfo(role);
    
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: () => _handleRoleSelection(context, role),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: roleInfo['color'].withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  roleInfo['icon'],
                  size: 48,
                  color: roleInfo['color'],
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                roleInfo['title'],
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: roleInfo['color'],
                ),
              ),
              const SizedBox(height: 12),

              // Description
              Text(
                roleInfo['description'],
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Button
              ElevatedButton(
                onPressed: () => _handleRoleSelection(context, role),
                style: ElevatedButton.styleFrom(
                  backgroundColor: roleInfo['color'],
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text('Get Started'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, dynamic> _getRoleInfo(UserRole role) {
    switch (role) {
      case UserRole.patient:
        return {
          'title': 'Patient',
          'description': 'Access healthcare services, book appointments, and consult with doctors',
          'icon': Icons.person,
          'color': AppColors.patientColor,
        };
      case UserRole.doctor:
        return {
          'title': 'Doctor',
          'description': 'Manage appointments, provide consultations, and care for patients',
          'icon': Icons.medical_services,
          'color': AppColors.doctorColor,
        };
      case UserRole.admin:
        return {
          'title': 'Admin',
          'description': 'Manage platform, users, equipment services, and system settings',
          'icon': Icons.admin_panel_settings,
          'color': AppColors.adminColor,
        };
      case UserRole.alamgir:
        return {
          'title': 'Alamgir Welfare',
          'description': 'Manage equipment requests, inventory, and delivery services',
          'icon': Icons.local_hospital,
          'color': AppColors.alamgirColor,
        };
    }
  }

  void _handleRoleSelection(BuildContext context, UserRole role) {
    // Show selection dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${_getRoleInfo(role)['title']}'),
        content: const Text('Do you want to login or register as a new user?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Navigate to login
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
              );
            },
            child: const Text('Login'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Navigate to registration based on role
              Widget screen;
              switch (role) {
                case UserRole.patient:
                  screen = const PatientRegisterScreen();
                  break;
                case UserRole.doctor:
                  screen = const DoctorRegisterScreen();
                  break;
                case UserRole.admin:
                  // Admin registration not available publicly
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Admin accounts are created by system administrators'),
                    ),
                  );
                  return;
                case UserRole.alamgir:
                  // Alamgir registration not available publicly
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Alamgir accounts are created by system administrators'),
                    ),
                  );
                  return;
              }
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => screen),
              );
            },
            child: const Text('Register'),
          ),
        ],
      ),
    );
  }
}

