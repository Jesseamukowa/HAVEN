import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _collegeController = TextEditingController();
  final _departmentController = TextEditingController();
  final _specializationController = TextEditingController();

  UserRole _selectedRole = UserRole.student;
  int? _selectedYear;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _collegeController.dispose();
    _departmentController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);

      // We pass ALL the required fields to the AuthService here
      final result = await authService.signUpWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName: _fullNameController.text.trim(),
        role: _selectedRole,
        // --- ADD THESE NEW PARAMETERS ---
        collegeName: _collegeController.text.trim(),
        // Only send department and year if they are a student
        department: _selectedRole == UserRole.student
            ? _departmentController.text.trim()
            : null,
        yearOfStudy: _selectedRole == UserRole.student
            ? _selectedYear
            : null,
        // Only send specialization if they are a counsellor
        specialization: _selectedRole == UserRole.counsellor
            ? _specializationController.text.trim()
            : null,
      );

      if (result != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created! Please sign in.'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        // This will now show the detailed error from FastAPI (e.g., "Year must be an integer")
        String errorMsg = e.toString().replaceAll('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: AppTheme.accentRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppTheme.primaryBlue,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('I am a...', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _RoleCard(
                            title: 'Student',
                            icon: Icons.school_rounded,
                            isSelected: _selectedRole == UserRole.student,
                            onTap: () => setState(() => _selectedRole = UserRole.student),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _RoleCard(
                            title: 'Counsellor',
                            icon: Icons.psychology_rounded,
                            isSelected: _selectedRole == UserRole.counsellor,
                            onTap: () => setState(() => _selectedRole = UserRole.counsellor),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    _buildTextField(controller: _fullNameController, label: 'Full Name', icon: Icons.person_outlined, validator: (v) => v!.isEmpty ? 'Enter your name' : null),
                    const SizedBox(height: 16),
                    _buildTextField(controller: _emailController, label: 'Email', icon: Icons.email_outlined, type: TextInputType.emailAddress, validator: (v) => !v!.contains('@') ? 'Enter a valid email' : null),
                    const SizedBox(height: 16),
                    _buildTextField(controller: _collegeController, label: 'College Name', icon: Icons.location_city_rounded, validator: (v) => v!.isEmpty ? 'Enter college' : null),
                    const SizedBox(height: 16),

                    if (_selectedRole == UserRole.student) ...[
                      _buildTextField(controller: _departmentController, label: 'Department', icon: Icons.category_rounded, validator: (v) => v!.isEmpty ? 'Enter department' : null),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        value: _selectedYear,
                        decoration: const InputDecoration(labelText: 'Year of Study', prefixIcon: Icon(Icons.calendar_today_rounded)),
                        items: [1, 2, 3, 4, 5, 6].map((y) => DropdownMenuItem(value: y, child: Text('Year $y'))).toList(),
                        onChanged: (v) => setState(() => _selectedYear = v),
                        validator: (v) => v == null ? 'Select year' : null,
                      ),
                    ] else ...[
                      _buildTextField(controller: _specializationController, label: 'Specialization', icon: Icons.psychology_rounded, validator: (v) => v!.isEmpty ? 'Enter specialization' : null),
                    ],

                    const SizedBox(height: 16),
                    _buildPasswordField(controller: _passwordController, label: 'Password', obscure: _obscurePassword, onToggle: () => setState(() => _obscurePassword = !_obscurePassword), validator: (v) => v!.length < 6 ? 'Min 6 characters' : null),
                    const SizedBox(height: 16),
                    _buildPasswordField(controller: _confirmPasswordController, label: 'Confirm Password', obscure: _obscureConfirmPassword, onToggle: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword), validator: (v) => v != _passwordController.text ? 'Passwords match fail' : null),

                    const SizedBox(height: 32),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleSignUp,
                        child: const Text('Create Account'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(25.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: AppTheme.primaryBlue),
                        SizedBox(height: 16),
                        Text("Creating your Safe Space...", style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- HELPER METHODS (Now inside the class) ---
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType type = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      validator: validator,
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outlined),
        suffixIcon: IconButton(
          icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          onPressed: onToggle,
        ),
      ),
      validator: validator,
    );
  }
}

// --- SEPARATE WIDGET CLASS (Outside the state class) ---
class _RoleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue : AppTheme.lightGray,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: isSelected ? Colors.white : AppTheme.mediumText),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.mediumText,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}