import 'package:birrawrapped/providers/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Obre la pantalla d'unir-se al grup quan hi ha una invitació pendent.
/// Embolcalla les pantalles on l'usuari ja ha iniciat sessió, de manera que la
/// invitació s'espera fins que acabi el splash, el login o el registre.
class PendingInviteHandler extends StatelessWidget {
  final Widget child;

  const PendingInviteHandler({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasInvite = context.select<UserProvider, bool>(
      (up) => up.pendingGroupCode != null,
    );

    if (hasInvite) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final code = context.read<UserProvider>().takePendingGroupCode();
        if (code != null) {
          Navigator.pushNamed(context, '/joinGroup', arguments: code);
        }
      });
    }

    return child;
  }
}
