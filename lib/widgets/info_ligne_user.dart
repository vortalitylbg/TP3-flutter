import 'package:flutter/material.dart';

class InfoLigneUser extends StatelessWidget {
  final IconData? icone;
  final String label;
  final String valeur;

  const InfoLigneUser({
    super.key,
    this.icone,
    required this.label,
    required this.valeur,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          icone != null ? Icon(icone, size: 20) : const SizedBox(width: 20),
          const SizedBox(width: 12),
          Text(
            '$label : ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(valeur, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
