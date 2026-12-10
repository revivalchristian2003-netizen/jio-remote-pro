enum RemoteCommand {
  dpadUp('dpad_up', 'Up', true),
  dpadDown('dpad_down', 'Down', true),
  dpadLeft('dpad_left', 'Left', true),
  dpadRight('dpad_right', 'Right', true),
  ok('ok', 'OK / Select', true),
  back('back', 'Back', true),
  home('home', 'Home', true),
  menu('menu', 'Menu', true),
  volumeUp('volume_up', 'Volume Up', true),
  volumeDown('volume_down', 'Volume Down', true),
  mute('mute', 'Mute', true),
  channelUp('channel_up', 'Channel Up', true),
  channelDown('channel_down', 'Channel Down', true),
  playPause('play_pause', 'Play / Pause', true),
  rewind('rewind', 'Rewind', true),
  fastForward('fast_forward', 'Fast Forward', true),
  stop('stop', 'Stop', true),
  nextTrack('next_track', 'Next', true),
  prevTrack('prev_track', 'Previous', true),
  voiceSearch('voice_search', 'STB Voice Search', true),
  power('power', 'Power', true),
  digit0('digit_0', '0', true),
  digit1('digit_1', '1', true),
  digit2('digit_2', '2', true),
  digit3('digit_3', '3', true),
  digit4('digit_4', '4', true),
  digit5('digit_5', '5', true),
  digit6('digit_6', '6', true),
  digit7('digit_7', '7', true),
  digit8('digit_8', '8', true),
  digit9('digit_9', '9', true),
  backspace('backspace', 'Clear', true),
  info('info', 'Info', true);

  final String wireName;
  final String label;
  final bool isStandardHidSupported;

  const RemoteCommand(this.wireName, this.label, this.isStandardHidSupported);
}
