import 'package:flutter/material.dart';
import '../controllers/bandeira_quiz_controller.dart';
import '../models/estado_bandeira.dart';
import '../services/sound_service.dart';
import 'resultado_screen.dart';

class BandeiraQuizScreen extends StatefulWidget {
  final Dificuldade dificuldade;
  const BandeiraQuizScreen({super.key, required this.dificuldade});

  @override
  State<BandeiraQuizScreen> createState() => _BandeiraQuizScreenState();
}

class _BandeiraQuizScreenState extends State<BandeiraQuizScreen> {
  late BandeiraQuizController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BandeiraQuizController(dificuldade: widget.dificuldade)
      ..addListener(_aoAtualizar);
  }

  void _aoAtualizar() {
    if (_controller.jogoEncerrado) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultadoScreen(
              pontuacao: _controller.pontuacao,
              acertos: _controller.acertosSessao,
              erros: _controller.erradosSessao,
              novasConquistas: _controller.novasConquistas,
            ),
          ),
        );
      });
      return;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_aoAtualizar);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final questao = _controller.questaoAtual;
    if (questao == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final respondida = _controller.ultimaRespostaCorreta != null;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            3,
            (i) => Icon(
              i < _controller.vidas ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
              size: 20,
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('${_controller.pontuacao} pts',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('Qual estado tem esta bandeira?',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Container(
              width: 220,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Image.asset(
                questao.correta.assetBandeira,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Center(child: Icon(Icons.flag, size: 48)),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.4,
                children: questao.alternativas.map((estado) {
                  return _BotaoAlternativa(
                    estado: estado,
                    respondida: respondida,
                    correta: questao.correta,
                    onTap:
                        respondida ? null : () => _controller.responder(estado),
                  );
                }).toList(),
              ),
            ),
            if (respondida) ...[
              _CartaoEducativo(estado: questao.correta),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  SoundService.instance.tocar(SomTipo.clique);
                  _controller.avancar();
                },
                child: const Text('Próxima'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BotaoAlternativa extends StatelessWidget {
  final EstadoBandeira estado;
  final EstadoBandeira correta;
  final bool respondida;
  final VoidCallback? onTap;

  const _BotaoAlternativa({
    required this.estado,
    required this.correta,
    required this.respondida,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color? cor;
    if (respondida) {
      if (estado.sigla == correta.sigla) {
        cor = Colors.green.shade100;
      }
    }
    return ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: cor),
      onPressed: onTap,
      child: Text(estado.nome, textAlign: TextAlign.center),
    );
  }
}

class _CartaoEducativo extends StatelessWidget {
  final EstadoBandeira estado;
  const _CartaoEducativo({required this.estado});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(estado.nome,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            Text('Capital: ${estado.capital}'),
            Text('Região: ${estado.regiaoNome}'),
            const SizedBox(height: 6),
            Text(estado.curiosidade,
                style: const TextStyle(fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }
}
