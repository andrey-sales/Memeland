import 'package:material_ui/material_ui.dart';

Future<void> showAboutApp(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Sobre o aplicativo'),
      content: const Text(
        'Trabalho acadêmico sobre o padrão de projeto Bridge (GoF), '
        'usando uma API de GIFs animados.\n\n'
        'Desenvolvido por Andrey Sales.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
      ],
    ),
  );
}
