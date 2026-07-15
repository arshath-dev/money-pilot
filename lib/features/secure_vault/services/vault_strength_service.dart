class VaultStrengthService {
  static String calculateStrength(String password) {
    if (password.isEmpty) return 'None';

    int score = 0;
    
    if (password.length > 8) score++;
    if (password.length > 12) score++;
    if (password.length >= 16) score++;
    
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[a-z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[!@#\$%^&*()-_=+\[\]{}|;:,.<>?]'))) score++;

    if (score < 3) return 'Weak';
    if (score < 5) return 'Fair';
    if (score < 7) return 'Good';
    return 'Strong';
  }
}
