import 'package:flutter/material.dart';
import '../services/sound_service.dart';

class ResultadoScreen extends StatelessWidget {
  final int pontuacao;
  final int acertos;
  final int erros;
  final List<String> novasConquistas;

  const ResultadoScreen({
    super.key,
    required this.pontuacao,
    required this.acertos,
    required this.erros,
    required this.novasConquistas,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resultado')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events, size: 64, color: Colors.amber),
            const SizedBox(height: 16),
            Text('$pontuacao pontos',
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('$acertos acertos · $erros erros'),
            if (novasConquistas.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text('Nova conquista desbloqueada!',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...novasConquistas.map((c) => Chip(
                    avatar: const Icon(Icons.star, size: 18),
                    label: Text(c),
                  )),
            ],
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                SoundService.instance.tocar(SomTipo.clique);
                Navigator.popUntil(context, (r) => r.isFirst);
              },
              child: const Text('Voltar ao início'),
            ),
          ],
        ),
      ),
    );
  }
}
