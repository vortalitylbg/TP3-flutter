import 'package:flutter/material.dart';
import 'package:flutter_tp2/services/api/gestionUsr/usr_api.dart';

class TwoFaUser extends StatefulWidget {
  const TwoFaUser({super.key, required this.email, this.token});

  final String email;
  final String? token;

  @override
  State<TwoFaUser> createState() => _TwoFaUserState();
}

class _TwoFaUserState extends State<TwoFaUser> {
  final TextEditingController codeController = TextEditingController();
  bool isLoading = false;

  Future<void> _validateCode() async {
    final String code = codeController.text.trim();

    if (code.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir le code de vérification'),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    final result = await UsrApi().verifyTwoFactorCode(
      email: widget.email,
      code: code,
      token: widget.token ?? UsrApi.currentToken,
    );

    if (!mounted) return;

    setState(() => isLoading = false);

    if (result['ok'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message']?.toString() ?? 'Code validé')),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result['message']?.toString() ?? 'Code invalide')),
    );
  }

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vérification 2FA')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Code envoyé à : ${widget.email}'),
            const SizedBox(height: 16),
            TextField(
              controller: codeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Code de vérification',
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _validateCode,
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Valider'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
