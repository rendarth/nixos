{ ... }:

{
  xdg.configFile."aerospace/aerospace.toml".text = ''
    start-at-login = true

    after-startup-command = [
      'exec-and-forget /opt/homebrew/bin/borders active_color=0xff89b4fa inactive_color=0xff45475a width=4.0',
      'exec-and-forget /opt/homebrew/bin/brew services start sketchybar',
    ]

    exec-on-workspace-change = [
      '/bin/bash', '-c',
      '/opt/homebrew/bin/sketchybar --trigger aerospace_workspace_change FOCUSED_WORKSPACE=$AEROSPACE_FOCUSED_WORKSPACE',
    ]

    enable-normalization-flatten-containers = true
    enable-normalization-opposite-orientation-for-nested-containers = true
    default-root-container-layout = 'tiles'
    default-root-container-orientation = 'auto'
    on-focused-monitor-changed = ['move-mouse monitor-lazy-center']

    [gaps]
    inner.horizontal = 8
    inner.vertical = 8
    outer.left = 8
    outer.bottom = 8
    outer.top = 38
    outer.right = 8

    [mode.main.binding]
    # App launchers (mirroring spear-of-hope MangoWM where practical)
    cmd-enter = 'exec-and-forget open -na Alacritty'
    cmd-b = 'exec-and-forget open -a "Brave Browser"'
    cmd-e = 'exec-and-forget open -a Finder'

    # Window focus (Cmd + hjkl)
    cmd-h = 'focus left'
    cmd-j = 'focus down'
    cmd-k = 'focus up'
    cmd-l = 'focus right'

    # Move windows (Cmd + Shift + hjkl)
    cmd-shift-h = 'move left'
    cmd-shift-j = 'move down'
    cmd-shift-k = 'move up'
    cmd-shift-l = 'move right'

    # Layout & fullscreen
    cmd-f = 'fullscreen'
    cmd-shift-space = 'layout floating tiling'
    cmd-slash = 'layout tiles horizontal vertical'
    cmd-comma = 'layout accordion horizontal vertical'

    # Workspaces 1-9
    cmd-1 = 'workspace 1'
    cmd-2 = 'workspace 2'
    cmd-3 = 'workspace 3'
    cmd-4 = 'workspace 4'
    cmd-5 = 'workspace 5'
    cmd-6 = 'workspace 6'
    cmd-7 = 'workspace 7'
    cmd-8 = 'workspace 8'
    cmd-9 = 'workspace 9'

    # Move window to workspace 1-9
    cmd-shift-1 = 'move-node-to-workspace 1'
    cmd-shift-2 = 'move-node-to-workspace 2'
    cmd-shift-3 = 'move-node-to-workspace 3'
    cmd-shift-4 = 'move-node-to-workspace 4'
    cmd-shift-5 = 'move-node-to-workspace 5'
    cmd-shift-6 = 'move-node-to-workspace 6'
    cmd-shift-7 = 'move-node-to-workspace 7'
    cmd-shift-8 = 'move-node-to-workspace 8'
    cmd-shift-9 = 'move-node-to-workspace 9'

    # Reload AeroSpace config
    cmd-shift-r = 'reload-config'
  '';
}
