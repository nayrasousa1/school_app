import 'package:flutter/material.dart';
import '../services/sound_service.dart';

class ConfigSomTile extends StatefulWidget {
  const ConfigSomTile({super.key});

  @override
  State<ConfigSomTile> createState() => _ConfigSomTileState();
}

class _ConfigSomTileState extends State<ConfigSomTile> {
  @override
  Widget build(BuildContext context) {
    final ativado = SoundService.instance.ativado;
    return SwitchListTile(
      secondary: Icon(ativado ? Icons.volume_up : Icons.volume_off),
      title: const Text('Sons'),
      subtitle: Text(
          ativado ? 'Efeitos sonoros ativados' : 'Efeitos sonoros desativados'),
      value: ativado,
      onChanged: (valor) async {
        await SoundService.instance.alternar(valor);
        setState(() {});
      },
    );
  }
}
