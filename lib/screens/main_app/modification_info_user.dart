import 'package:flutter/material.dart';
import 'package:flutter_tp2/models/usr.dart';
import 'package:flutter_tp2/services/api/gestionUsr/usr_api.dart';

class ModificationInfoUser extends StatefulWidget {
  const ModificationInfoUser({super.key, required this.user});

  final Usr user;

  @override
  State<ModificationInfoUser> createState() => _ModificationInfoUserState();
}

class _ModificationInfoUserState extends State<ModificationInfoUser> {
  late final TextEditingController _nomModifUser;
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nomModifUser = TextEditingController(text: widget.user.nom ?? '');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final result = await UsrApi.updateProfile(
        nomUsr: _nomModifUser.text.trim(),
      );

      if (!mounted) return;
      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Échec de la mise à jour du profil.')),
        );
        return;
      }

      Navigator.pop(context, result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la mise à jour du profil : $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _nomModifUser.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier les informations utilisateur'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextFormField(
                    controller: _nomModifUser,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Nom',
                      hintText: 'Entrez votre nom',
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Le nom ne peut pas être vide.'
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Enregistrer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
