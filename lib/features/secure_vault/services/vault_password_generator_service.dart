import 'dart:math';

class VaultPasswordGeneratorService {
  static String generatePassword({
    int length = 16,
    bool includeUppercase = true,
    bool includeLowercase = true,
    bool includeNumbers = true,
    bool includeSymbols = true,
  }) {
    const uppercaseChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const lowercaseChars = 'abcdefghijklmnopqrstuvwxyz';
    const numberChars = '0123456789';
    const symbolChars = '!@#\$%^&*()-_=+[]{}|;:,.<>?';

    String chars = '';
    if (includeUppercase) chars += uppercaseChars;
    if (includeLowercase) chars += lowercaseChars;
    if (includeNumbers) chars += numberChars;
    if (includeSymbols) chars += symbolChars;

    if (chars.isEmpty) {
      chars = lowercaseChars; // fallback
    }

    final random = Random.secure();
    final charsList = chars.split('');
    charsList.shuffle(random);

    String password = '';
    
    // Ensure at least one of each requested type is present
    if (includeUppercase) password += uppercaseChars[random.nextInt(uppercaseChars.length)];
    if (includeLowercase) password += lowercaseChars[random.nextInt(lowercaseChars.length)];
    if (includeNumbers) password += numberChars[random.nextInt(numberChars.length)];
    if (includeSymbols) password += symbolChars[random.nextInt(symbolChars.length)];

    // Fill the rest
    for (int i = password.length; i < length; i++) {
      password += charsList[random.nextInt(charsList.length)];
    }

    // Shuffle the final password so the guaranteed chars aren't always at the start
    final passwordList = password.split('');
    passwordList.shuffle(random);
    return passwordList.join('');
  }
}
