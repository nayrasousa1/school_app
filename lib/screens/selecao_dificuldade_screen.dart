import 'package:flutter/material.dart';
import '../models/estado_bandeira.dart';
import '../services/sound_service.dart';
import 'bandeira_quiz_screen.dart';

class SelecaoDificuldadeScreen extends StatelessWidget {
  const SelecaoDificuldadeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Adivinhe a Bandeira')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Escolha a dificuldade',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 24),
            _CartaoDificuldade(
              titulo: 'Fácil',
              descricao: 'Alternativas de regiões bem diferentes',
              dificuldade: Dificuldade.facil,
            ),
            const SizedBox(height: 12),
            _CartaoDificuldade(
              titulo: 'Médio',
              descricao: 'Alternativas sorteadas entre todos os estados',
              dificuldade: Dificuldade.medio,
            ),
            const SizedBox(height: 12),
            _CartaoDificuldade(
              titulo: 'Difícil',
              descricao: 'Alternativas da mesma região (bandeiras parecidas)',
              dificuldade: Dificuldade.dificil,
            ),
          ],
        ),
      ),
    );
  }
}

class _CartaoDificuldade extends StatelessWidget {
  final String titulo;
  final String descricao;
  final Dificuldade dificuldade;

  const _CartaoDificuldade({
    required this.titulo,
    required this.descricao,
    required this.dificuldade,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title:
            Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(descricao),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          SoundService.instance.tocar(SomTipo.clique);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BandeiraQuizScreen(dificuldade: dificuldade),
            ),
          );
        },
      ),
    );
  }
}
