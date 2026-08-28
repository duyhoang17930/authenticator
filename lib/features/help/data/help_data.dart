class FaqItem {
  final String id;
  final String category;
  final String question;
  final String shortAnswer;
  final String fullAnswer;

  const FaqItem({
    required this.id,
    required this.category,
    required this.question,
    required this.shortAnswer,
    required this.fullAnswer,
  });
}

class GuideStep {
  final String title;
  final String description;
  final String imageUrl;

  const GuideStep({
    required this.title,
    required this.description,
    required this.imageUrl,
  });
}

class GuideItem {
  final String id;
  final String serviceName;
  final String logoUrl;
  final String title;
  final String date;
  final List<GuideStep> steps;

  const GuideItem({
    required this.id,
    required this.serviceName,
    required this.logoUrl,
    required this.title,
    required this.date,
    required this.steps,
  });
}

final List<FaqItem> faqList = [
  FaqItem(
    id: 'f1',
    category: 'Get Started',
    question: 'What is 2-Factor Authentication (2FA)?',
    shortAnswer: '2FA adds an extra layer of security to your accounts.',
    fullAnswer: 'Two-Factor Authentication (2FA) is a security process in which users provide two different authentication factors to verify themselves. This better protects both the user\'s credentials and the resources the user can access.',
  ),
  FaqItem(
    id: 'f2',
    category: 'Get Started',
    question: 'How do I add a new account?',
    shortAnswer: 'Tap the + button and scan the QR code provided by the service.',
    fullAnswer: 'To add a new account, tap the "+" button on the main screen. You can either scan a QR code provided by the service you want to secure, or enter the setup key manually.',
  ),
  FaqItem(
    id: 'f3',
    category: 'Setting Up',
    question: 'Where do I find the setup key?',
    shortAnswer: 'The setup key is provided by the service when enabling 2FA.',
    fullAnswer: 'When you enable 2FA on a service (like Google, Facebook, etc.), they usually display a QR code. Look for an option that says "Can\'t scan it?" or "Enter key manually" to see the setup key.',
  ),
  FaqItem(
    id: 'f4',
    category: 'Setting Up',
    question: 'Why are the codes changing?',
    shortAnswer: 'Codes are time-based and expire every 30 seconds.',
    fullAnswer: 'The app generates Time-based One-Time Passwords (TOTP). These codes are uniquely tied to your device and the current time, ensuring that even if someone intercepts a code, it becomes useless after 30 seconds.',
  ),
  FaqItem(
    id: 'f5',
    category: 'Security',
    question: 'What if I lose my phone?',
    shortAnswer: 'Use backup codes provided by your services to recover accounts.',
    fullAnswer: 'If you lose your phone, you will need to use the backup codes that each service provided when you first enabled 2FA. It is highly recommended to store those backup codes in a safe place.',
  ),
  FaqItem(
    id: 'f6',
    category: 'Security',
    question: 'Are my codes stored securely?',
    shortAnswer: 'Yes, all data is encrypted on your device.',
    fullAnswer: 'Yes, your setup keys are encrypted using bank-grade encryption and stored securely in your device\'s hardware keychain. They are never sent to any server.',
  ),
  FaqItem(
    id: 'f7',
    category: 'Troubleshooting',
    question: 'My codes are not working, what should I do?',
    shortAnswer: 'Check your device\'s time settings.',
    fullAnswer: 'If your codes are being rejected, it is usually because your device\'s time is out of sync. Go to your phone\'s settings and ensure that the Date & Time is set to "Automatic" or "Provided by network".',
  ),
  FaqItem(
    id: 'f8',
    category: 'General',
    question: 'Can I transfer my accounts to a new phone?',
    shortAnswer: 'Currently, you must disable and re-enable 2FA on your services.',
    fullAnswer: 'For security reasons, direct transfer is currently limited. The safest way to move to a new device is to log into your services using your old device (or backup codes), disable 2FA, and re-enable it by scanning the new QR codes with your new device.',
  ),
];

final List<GuideItem> guideList = [
  GuideItem(
    id: 'g1',
    serviceName: 'Amazon',
    logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/a/a9/Amazon_logo.svg',
    title: 'How to enable 2FA for your Amazon account',
    date: '07 Nov 2025',
    steps: [
      GuideStep(
        title: 'Go to Login & Security',
        description: 'Log in to Amazon, go to "Your Account" and select "Login & security".',
        imageUrl: '',
      ),
      GuideStep(
        title: 'Turn on 2-Step Verification',
        description: 'Click "Turn on" next to 2-Step Verification and choose Authenticator App.',
        imageUrl: '',
      ),
      GuideStep(
        title: 'Scan QR Code',
        description: 'Open this Authenticator app, tap the Add button, and scan the QR code displayed on Amazon.',
        imageUrl: '',
      ),
    ],
  ),
  GuideItem(
    id: 'g2',
    serviceName: 'Binance',
    logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/e/e8/Binance_Logo.svg',
    title: 'How to Enable 2FA for Your Binance Account',
    date: '07 Nov 2025',
    steps: [
      GuideStep(
        title: 'Navigate to Security Settings',
        description: 'Log in to your Binance account, go to the profile icon, and select "Security".',
        imageUrl: '',
      ),
      GuideStep(
        title: 'Enable Authenticator App',
        description: 'In the Two-Factor Authentication (2FA) section, click "Enable" next to Binance/Google Authenticator.',
        imageUrl: '',
      ),
      GuideStep(
        title: 'Scan and Verify',
        description: 'Scan the QR code with this app, save the backup key, and enter the 6-digit code to verify.',
        imageUrl: '',
      ),
    ],
  ),
  GuideItem(
    id: 'g3',
    serviceName: 'Facebook',
    logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/0/05/Facebook_Logo_%282019%29.png',
    title: 'How to secure your Facebook with 2FA',
    date: '07 Nov 2025',
    steps: [
      GuideStep(
        title: 'Open Security Settings',
        description: 'Go to Facebook Settings -> Security and Login.',
        imageUrl: '',
      ),
      GuideStep(
        title: 'Set up 2FA',
        description: 'Scroll down to "Use two-factor authentication" and click Edit. Select "Authentication App".',
        imageUrl: '',
      ),
      GuideStep(
        title: 'Scan QR Code',
        description: 'Scan the QR code shown on screen using this app, then enter the generated code to confirm.',
        imageUrl: '',
      ),
    ],
  ),
  GuideItem(
    id: 'g4',
    serviceName: 'Coinbase',
    logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/c/c7/Coinbase_Logo_2013.png',
    title: 'Setup 2-Step Verification on Coinbase',
    date: '07 Nov 2025',
    steps: [
      GuideStep(
        title: 'Access Security Tab',
        description: 'Log into Coinbase, click your profile picture, select Settings, then click the Security tab.',
        imageUrl: '',
      ),
      GuideStep(
        title: 'Select Authenticator App',
        description: 'Under 2-step verification, click "Select" on Authenticator App.',
        imageUrl: '',
      ),
      GuideStep(
        title: 'Verify',
        description: 'Scan the QR code, enter the 6-digit code provided by this app, and click Enable.',
        imageUrl: '',
      ),
    ],
  ),
  GuideItem(
    id: 'g5',
    serviceName: 'Discord',
    logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/3/3c/Discord_Color_Text_Logo_%282015-2021%29.svg',
    title: 'Enable Two-Factor Authentication on Discord',
    date: '07 Nov 2025',
    steps: [
      GuideStep(
        title: 'Open User Settings',
        description: 'Click the gear icon next to your username to open User Settings.',
        imageUrl: '',
      ),
      GuideStep(
        title: 'Enable 2FA',
        description: 'Under My Account, click "Enable Two-Factor Auth".',
        imageUrl: '',
      ),
      GuideStep(
        title: 'Scan and Confirm',
        description: 'Scan the QR code with the app and enter the 6-digit login code. Download your backup codes!',
        imageUrl: '',
      ),
    ],
  ),
];
