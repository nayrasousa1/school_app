import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/estado_bandeira.dart';
import '../services/sound_service.dart';

class QuestaoBandeira {
  final EstadoBandeira correta;
  final List<EstadoBandeira> alternativas; // 4 opções, uma correta
  QuestaoBandeira({required this.correta, required this.alternativas});
}

class BandeiraQuizController extends ChangeNotifier {
  final Dificuldade dificuldade;
  final Random _random = Random();

  static const _kAcertosKey = 'bandeiras_total_acertos';
  static const _kConquistasKey = 'bandeiras_conquistas';

  int pontuacao = 0;
  int vidas = 3;
  int acertosSessao = 0;
  int erradosSessao = 0;
  QuestaoBandeira? questaoAtual;
  bool jogoEncerrado = false;
  bool? ultimaRespostaCorreta;
  List<String> novasConquistas = [];

  late List<EstadoBandeira> _pool;
  final List<EstadoBandeira> _restantes = [];
  
BandeiraQuizController({required this.dificuldade}) {
    _pool = _poolPorDificuldade();
    _restantes.addAll(_pool);
    _restantes.shuffle(_random);
    _proximaQuestao();
  }

  // Dificuldade controla o "raio" de proximidade das alternativas erradas:
  // fácil = alternativas de regiões bem diferentes (fácil de descartar visualmente)
  // difícil = alternativas da MESMA região (bandeiras mais parecidas/confundíveis)
  List<EstadoBandeira> _poolPorDificuldade() => List.of(kEstadosBrasileiros);

  void _proximaQuestao() {
    if (_restantes.isEmpty || vidas <= 0) {
      jogoEncerrado = true;
      notifyListeners();
      return;
    }
    final correta = _restantes.removeLast();
    final erradas = _gerarAlternativasErradas(correta);
    final alternativas = [correta, ...erradas]..shuffle(_random);
    questaoAtual =
        QuestaoBandeira(correta: correta, alternativas: alternativas);
    ultimaRespostaCorreta = null;
    notifyListeners();
  }

  List<EstadoBandeira> _gerarAlternativasErradas(EstadoBandeira correta) {
    List<EstadoBandeira> candidatas;
    switch (dificuldade) {
      case Dificuldade.dificil:
        candidatas = kEstadosBrasileiros
            .where(
                (e) => e.regiao == correta.regiao && e.sigla != correta.sigla)
            .toList();
        break;
      case Dificuldade.medio:
        candidatas =
            kEstadosBrasileiros.where((e) => e.sigla != correta.sigla).toList();
        break;
      case Dificuldade.facil:
        candidatas = kEstadosBrasileiros
            .where((e) => e.regiao != correta.regiao)
            .toList();
        break;
    }
    candidatas.shuffle(_random);
    // Completa com estados de qualquer região se não houver 3 candidatas suficientes
    if (candidatas.length < 3) {
      final extras = kEstadosBrasileiros
          .where((e) => e.sigla != correta.sigla && !candidatas.contains(e))
          .toList()
        ..shuffle(_random);
      candidatas.addAll(extras);
    }
    return candidatas.take(3).toList();
  }

  Future<void> responder(EstadoBandeira escolhida) async {
    if (questaoAtual == null || jogoEncerrado) return;
    final correta = escolhida.sigla == questaoAtual!.correta.sigla;
    ultimaRespostaCorreta = correta;

    if (correta) {
      SoundService.instance.tocar(SomTipo.acerto);
      pontuacao += 10;
      acertosSessao++;
      await _registrarAcertoGlobal();
      // Se uma conquista foi desbloqueada, o som de conquista sobrepõe
      // o som de acerto (SoundService.tocar() para o som anterior).
      if (novasConquistas.isNotEmpty) {
        SoundService.instance.tocar(SomTipo.conquista);
      }
    } else {
      SoundService.instance.tocar(SomTipo.erro);
      vidas--;
      erradosSessao++;
    }
    notifyListeners();
  }

  void avancar() {
    _proximaQuestao();
  }

  Future<void> _registrarAcertoGlobal() async {
    final prefs = await SharedPreferences.getInstance();
    final totalAtual = (prefs.getInt(_kAcertosKey) ?? 0) + 1;
    await prefs.setInt(_kAcertosKey, totalAtual);

    final conquistasSalvas = prefs.getStringList(_kConquistasKey) ?? [];
    final desbloqueadasAgora = <String>[];

    void checar(String nome, int limite) {
      if (totalAtual >= limite && !conquistasSalvas.contains(nome)) {
        desbloqueadasAgora.add(nome);
      }
    }

    checar('Explorador Brasileiro', 10);
    checar('Geógrafo Iniciante', 20);
    if (totalAtual >= kEstadosBrasileiros.length &&
        !conquistasSalvas.contains('Mestre das Bandeiras')) {
      desbloqueadasAgora.add('Mestre das Bandeiras');
    }

    if (desbloqueadasAgora.isNotEmpty) {
      conquistasSalvas.addAll(desbloqueadasAgora);
      await prefs.setStringList(_kConquistasKey, conquistasSalvas);
      novasConquistas = desbloqueadasAgora;
    }
  }

  static Future<List<String>> conquistasDesbloqueadas() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_kConquistasKey) ?? [];
  }

  static Future<int> totalAcertosHistorico() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kAcertosKey) ?? 0;
  }
}
