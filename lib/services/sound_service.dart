import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SomTipo {
  acerto,
  erro,
  clique,
  conquista,
}

class SoundService {
  SoundService._();

  static final SoundService instance = SoundService._();

  final AudioPlayer _player = AudioPlayer();

  static const String _kSomAtivado = 'som_ativado';

  bool _ativado = true;

  bool get ativado => _ativado;

  /// Carrega a configuração salva.
  Future<void> inicializar() async {
    final prefs = await SharedPreferences.getInstance();
    _ativado = prefs.getBool(_kSomAtivado) ?? true;
  }

  /// Ativa ou desativa os efeitos sonoros.
  Future<void> alternar(bool valor) async {
    _ativado = valor;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSomAtivado, valor);
  }

  /// Toca um efeito sonoro.
  Future<void> tocar(SomTipo tipo) async {
    if (!_ativado) return;

    String arquivo;

    switch (tipo) {
      case SomTipo.acerto:
        arquivo = 'correct.mp3';
        break;

      case SomTipo.erro:
        arquivo = 'wrong.mp3';
        break;

      case SomTipo.clique:
        arquivo = 'click.mp3';
        break;

      case SomTipo.conquista:
        arquivo = 'victory.mp3';
        break;
    }

    // Interrompe o som anterior antes de tocar o próximo.
    await _player.stop();

    await _player.play(
      AssetSource('sounds/$arquivo'),
      mode: PlayerMode.lowLatency,
    );
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
