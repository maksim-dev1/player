import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

enum PlayerType { webrtc, vlc }

class PlayerWidget extends StatefulWidget {
  final PlayerType playerType;
  final String? urlVlcPlayer;
  const PlayerWidget({super.key, required this.playerType, this.urlVlcPlayer});

  @override
  State<PlayerWidget> createState() => _PlayerWidgetState();
}

class _PlayerWidgetState extends State<PlayerWidget> {
  late final _player = Player(configuration: PlayerConfiguration());
  late final _videoController = VideoController(_player);
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    if (widget.playerType == PlayerType.vlc) {
      initPlayer();
    }
  }

  void initPlayer() {
    _player.open(Media(widget.urlVlcPlayer ?? 'Not url'));

    //   _player.stream.error.listen((error) {
    //   setState(() {
    //     _hasError = true;
    //   });
    //   log(error.toString(), name: 'Player');
    // });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: DecoratedBox(
        decoration: BoxDecoration(color: Colors.red),
        child: Builder(
          builder: (context) {
            if (_hasError) {
              return Center(
                child: Text(
                  'Error loading video',
                  style: TextStyle(color: Colors.white),
                ),
              );
            }
            return Video(
              controller: _videoController,

              controls: (state) {
                return FirstPlayerControls(
                  player: state.widget.controller.player,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class FirstPlayerControls extends StatefulWidget {
  final Player player;

  const FirstPlayerControls({super.key, required this.player});

  @override
  State<FirstPlayerControls> createState() => _FirstPlayerControlsState();
}

class _FirstPlayerControlsState extends State<FirstPlayerControls> {
  late PlayerStream _playerStream;
  bool _showControls = true;
  Timer? _hideTimer;
  double _volumeBeforeMute = 100.0; // Сохраняем громкость перед mute

  @override
  void initState() {
    super.initState();
    _playerStream = widget.player.stream;
    _startHideTimer();
  }

  /// Запускает таймер для скрытия контролов
  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  /// Переключает видимость контролов
  void _toggleShowControls() {
    setState(() {
      _showControls = !_showControls;
    });

    if (_showControls) {
      _startHideTimer();
    } else {
      _hideTimer?.cancel();
    }
  }

  /// Переключает воспроизведение/пауза
  void _togglePlay() {
    widget.player.playOrPause();
    _startHideTimer();
  }

  /// Отключает/Включает звук
  void _toggleMute() {
    final currentVolume = widget.player.state.volume;

    if (currentVolume > 0) {
      _volumeBeforeMute = currentVolume; // Сохраняем текущую громкость
      widget.player.setVolume(0.0); // Отключаем звук
    } else {
      widget.player.setVolume(_volumeBeforeMute); // Возвращаем громкость
    }

    _startHideTimer(); // Перезапускаем таймер
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _toggleShowControls,
      child: AnimatedOpacity(
        opacity: _showControls ? 1.0 : 0.0,
        duration: Duration(milliseconds: 200),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black26, Colors.transparent, Colors.black26],
            ),
          ),
          child: Column(
            children: [
              Spacer(),
              Row(
                children: [
                  // Play/Pause кнопка
                  _PlayPauseButton(
                    isPlayingStream: _playerStream.playing,
                    onPressedPlayPauseButton: _togglePlay,
                  ),
                  // Кнопка Mute/Unmute
                  _MuteButton(
                    isValumeStream: _playerStream.volume,
                    onPressedMuteButton: _toggleMute,
                  ),
                  StreamBuilder(
                    stream: _playerStream.duration,
                    builder: (context, snapshotDuration) => StreamBuilder(
                      stream: _playerStream.position,
                      builder: (context, snapshotPosition) {
                        final duration = snapshotDuration.data ?? Duration.zero;
                        final position = snapshotPosition.data ?? Duration.zero;
                        return Text(
                          '${_formatDuration(position)} / ${_formatDuration(duration)}',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Кнопка Play/Pause
class _PlayPauseButton extends StatefulWidget {
  final Stream<bool> isPlayingStream;
  final void Function()? onPressedPlayPauseButton;
  const _PlayPauseButton({
    required this.isPlayingStream,
    required this.onPressedPlayPauseButton,
  });

  @override
  State<_PlayPauseButton> createState() => __PlayPauseButtonState();
}

class __PlayPauseButtonState extends State<_PlayPauseButton> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: widget.isPlayingStream,
      builder: (context, snapshot) {
        final isPlaying = snapshot.data ?? false;
        return IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: widget.onPressedPlayPauseButton,
          icon: Icon(
            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            color: Colors.white,
            size: 18,
          ),
        );
      },
    );
  }
}

// Кнопка Mute/Unmute
class _MuteButton extends StatefulWidget {
  final Stream<double> isValumeStream;
  final void Function()? onPressedMuteButton;
  const _MuteButton({
    required this.isValumeStream,
    required this.onPressedMuteButton,
  });

  @override
  State<_MuteButton> createState() => __MuteButtonState();
}

class __MuteButtonState extends State<_MuteButton> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<double>(
      stream: widget.isValumeStream,
      builder: (context, snapshot) {
        final volume = snapshot.data ?? 100.0;
        final isMuted = volume == 0;

        return IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: widget.onPressedMuteButton,
          icon: Icon(
            isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
            color: Colors.white,
            size: 18,
          ),
        );
      },
    );
  }
}

// Минималистичный виджет контролов
class MinimalistControls extends StatefulWidget {
  final Player player;

  const MinimalistControls({super.key, required this.player});

  @override
  State<MinimalistControls> createState() => _MinimalistControlsState();
}

class _MinimalistControlsState extends State<MinimalistControls> {
  bool _showControls = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showControls = !_showControls;
        });
      },
      child: Container(
        color: Colors.transparent,
        child: Stack(
          children: [
            // Loading indicator
            // Center(
            //   child: StreamBuilder<bool>(
            //     stream: widget.player.stream.buffering,
            //     builder: (context, snapshot) {
            //       if (snapshot.data == true) {
            //         return CircularProgressIndicator(
            //           color: Colors.white,
            //         );
            //       }
            //       return SizedBox.shrink();
            //     },
            //   ),
            // ),

            // Controls overlay
            AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: Duration(milliseconds: 300),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.3),
                      Colors.transparent,
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Progress bar
                    StreamBuilder<Duration>(
                      stream: widget.player.stream.position,
                      builder: (context, positionSnapshot) {
                        return StreamBuilder<Duration>(
                          stream: widget.player.stream.duration,
                          builder: (context, durationSnapshot) {
                            final position =
                                positionSnapshot.data ?? Duration.zero;
                            final duration =
                                durationSnapshot.data ?? Duration.zero;
                            final progress = duration.inMilliseconds > 0
                                ? position.inMilliseconds /
                                      duration.inMilliseconds
                                : 0.0;

                            return Column(
                              children: [
                                Slider(
                                  value: progress.clamp(0.0, 1.0),
                                  onChanged: (value) {
                                    final seekPosition = Duration(
                                      milliseconds:
                                          (value * duration.inMilliseconds)
                                              .round(),
                                    );
                                    widget.player.seek(seekPosition);
                                  },
                                  activeColor: Colors.white,
                                  inactiveColor: Colors.white.withOpacity(0.3),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _formatDuration(position),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        _formatDuration(duration),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),

                    // Play/Pause button
                    // Padding(
                    //   padding: EdgeInsets.only(bottom: 16, top: 8),
                    //   child: StreamBuilder<bool>(
                    //     stream: widget.player.stream.playing,
                    //     builder: (context, snapshot) {
                    //       final isPlaying = snapshot.data ?? false;
                    //       return IconButton(
                    //         onPressed: () {
                    //           widget.player.playOrPause();
                    //         },
                    //         icon: Icon(
                    //           isPlaying ? Icons.pause : Icons.play_arrow,
                    //           color: Colors.white,
                    //           size: 32,
                    //         ),
                    //       );
                    //     },
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }
}
