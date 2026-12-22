# VHS tape for the README recording. Do not run it by hand: demo/record.sh
# builds the isolated herdr and the acme run it needs, then runs vhs on it.
Output demo.gif
Set Shell bash
Set FontSize 16
Set Width 1280
Set Height 860
Set Padding 14
Set Margin 18
Set MarginFill "#0a0a0a"
Set BorderRadius 10
Set WindowBar Colorful
# Orca's dark mode: its default dark terminal palette (Ghostty Default Style
# Dark) on the app's dark background.
Set Theme { "name": "Orca Dark", "background": "#282c34", "foreground": "#ffffff", "cursor": "#ffffff", "selection": "#5a7898", "black": "#1d1f21", "red": "#cc6666", "green": "#b5bd68", "yellow": "#f0c674", "blue": "#81a2be", "magenta": "#b294bb", "cyan": "#8abeb7", "white": "#c5c8c6", "brightBlack": "#666666", "brightRed": "#d54e53", "brightGreen": "#b9ca4a", "brightYellow": "#e7c547", "brightBlue": "#7aa6da", "brightMagenta": "#c397d8", "brightCyan": "#70c0b1", "brightWhite": "#eaeaea" }
Set TypingSpeed 30ms

Hide
Type "cd $DEMO_DIR/acme && herdr"
Enter
Sleep 4s
Type "$DEMO_ROOT/demo/stage.sh"
Enter
Sleep 2s
Show
Sleep 31500ms
