# Mousiki Player Controls Guide

## Quick start

1. Use `↑` / `↓` to pick a song.
2. Press `Enter` to play it.
3. Press `p` to pause or resume.
4. Press `q` to quit.

## Playback

| Key | What it does |
| --- | --- |
| `Enter` | Play the selected song |
| `p` | Play / pause |
| `n` | Next song |
| `b` | Previous song |
| `←` / `→` | Seek backward / forward |
| `1` | Volume down |
| `2` | Volume up |
| `m` | Shuffle on / off |
| `r` | Repeat mode |

## Browsing and queue

| Key | What it does |
| --- | --- |
| `↑` / `↓` | Move the selection |
| `Tab` | Switch between panels |
| `a` | Add the selected song to the queue |
| `d` | Remove the selected song from the queue |
| `f` | Filter by folder |
| `c` | Clear search and filters |

## Search

**Songs on your computer:** press `/`, then type the song name.

**Songs online:** type `/s:` followed by the song name, for example `/s: believer`, then press `Enter`.

**Save an online song:** press `y` while it is playing.

## Changing the keys

Edit the config file:

- **Windows:** `%USERPROFILE%\.config\mousiki\config.txt`
- **Linux / macOS:** `$HOME/.config/mousiki/config.txt`

To add your own music folder, add a line like this:

```
LocalMusicPath=D:\MyMusic
```

## If a key does nothing

- If you are typing in the search box, keys are entered as text. Leave the search first.
- Click the terminal window so it has focus.
- Check whether the key was changed in `config.txt`.
