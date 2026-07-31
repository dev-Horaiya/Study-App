Put your background sound files here, e.g.:
  rain.mp3
  white_noise.mp3
  cafe.mp3

Then list them in SoundOption entries in lib/screens/focus_screen.dart
(the `asset` field, e.g. 'sounds/rain.mp3' — path is relative to assets/).

No file is bundled by default since this project only contains code.
If no file is present, the sound toggle will just show an error snackbar
when tapped — everything else on this screen still works offline.
