import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/presentation/settings_viewmodel.dart';

enum SoundEffect {
  tap,
  eat,
  gameOver,
  placePiece,
  win,
}

abstract class AudioService {
  Future<void> play(SoundEffect effect);
}

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioServiceImpl(ref);
  ref.onDispose(() => service.dispose());
  return service;
});

class AudioServiceImpl implements AudioService {
  final Ref _ref;
  final Map<SoundEffect, AudioPlayer> _players = {};

  AudioServiceImpl(this._ref);

  AudioPlayer _getPlayer(SoundEffect effect) {
    return _players.putIfAbsent(effect, () => AudioPlayer());
  }

  @override
  Future<void> play(SoundEffect effect) async {
    final settingsAsync = _ref.read(settingsViewModelProvider);
    final isMuted = settingsAsync.value?.isMuted ?? false;
    if (isMuted) return;

    final player = _getPlayer(effect);
    await player.stop();
    await player.play(AssetSource(_getPath(effect)));
  }

  String _getPath(SoundEffect effect) {
    switch (effect) {
      case SoundEffect.tap:
        return 'sounds/tap.mp3';
      case SoundEffect.eat:
        return 'sounds/eat.mp3';
      case SoundEffect.gameOver:
        return 'sounds/gameOver.mp3';
      case SoundEffect.placePiece:
        return 'sounds/placePiece.mp3';
      case SoundEffect.win:
        return 'sounds/win.mp3';
    }
  }

  void dispose() {
    for (final player in _players.values) {
      player.dispose();
    }
    _players.clear();
  }
}
