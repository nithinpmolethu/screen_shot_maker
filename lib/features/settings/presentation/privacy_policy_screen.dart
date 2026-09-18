import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privacy Policy for Screenshot Maker',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Your privacy is important to us. It is Screenshot Maker\'s policy to respect your privacy regarding any information we may collect from you across our website, and other sites we own and operate.',
            ),
            const SizedBox(height: 16),
            Text(
              'Data Storage',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Screenshot Maker is a client-side application. Your projects and screenshots are stored locally on your device. We do not upload your images or design data to our servers unless explicitly requested by you through an export or sharing feature (which is currently not implemented).',
            ),
            const SizedBox(height: 16),
            Text(
              'Information We Collect',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'We only ask for personal information when we truly need it to provide a service to you. We collect it by fair and lawful means, with your knowledge and consent. We also let you know why we’re collecting it and how it will be used.',
            ),
            const SizedBox(height: 16),
            const Text(
              'You are free to refuse our request for your personal information, with the understanding that we may be unable to provide you with some of your desired services.',
            ),
            const SizedBox(height: 16),
            const Text(
              'Your continued use of our app will be regarded as acceptance of our practices around privacy and personal information. If you have any questions about how we handle user data and personal information, feel free to contact us.',
            ),
            const SizedBox(height: 32),
            Text(
              'Last updated: September 18, 2026',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
