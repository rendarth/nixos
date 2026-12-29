{ ... }:

{
  xdg.configFile."sketchybar/sketchybarrc" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash

      PLUGIN_DIR="$HOME/.config/sketchybar/plugins"

      sketchybar --bar \
        height=32 \
        blur_radius=20 \
        position=top \
        topmost=on \
        sticky=on \
        padding_left=10 \
        padding_right=10 \
        color=0xcc1e1e2e \
        shadow=off

      sketchybar --default \
        icon.font="JetBrainsMono Nerd Font:Bold:13.0" \
        label.font="JetBrainsMono Nerd Font:Medium:13.0" \
        icon.color=0xffcdd6f4 \
        label.color=0xffcdd6f4 \
        padding_left=6 \
        padding_right=6

      sketchybar --add event aerospace_workspace_change

      for sid in 1 2 3 4 5 6 7 8 9; do
        sketchybar --add item space.$sid left \
          --subscribe space.$sid aerospace_workspace_change \
          --set space.$sid \
            background.color=0x4489b4fa \
            background.corner_radius=6 \
            background.height=22 \
            background.drawing=off \
            label="$sid" \
            click_script="/opt/homebrew/bin/aerospace workspace $sid" \
            script="$PLUGIN_DIR/aerospace.sh $sid"
      done

      sketchybar --add item front_app left \
        --set front_app \
          icon.drawing=off \
          label.padding_left=10 \
          script="$PLUGIN_DIR/front_app.sh" \
        --subscribe front_app front_app_switched

      sketchybar --add item clock right \
        --set clock \
          update_freq=10 \
          script="$PLUGIN_DIR/clock.sh"

      sketchybar --add item battery right \
        --set battery \
          update_freq=60 \
          script="$PLUGIN_DIR/battery.sh" \
        --subscribe battery system_woke power_source_change

      sketchybar --add item volume right \
        --set volume \
          script="$PLUGIN_DIR/volume.sh" \
        --subscribe volume volume_change

      sketchybar --update
    '';
  };

  xdg.configFile."sketchybar/plugins/aerospace.sh" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash
      if [ "$1" = "$FOCUSED_WORKSPACE" ]; then
        sketchybar --set "$NAME" background.drawing=on label.color=0xff89b4fa
      else
        sketchybar --set "$NAME" background.drawing=off label.color=0xffcdd6f4
      fi
    '';
  };

  xdg.configFile."sketchybar/plugins/front_app.sh" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash
      if [ "$SENDER" = "front_app_switched" ]; then
        sketchybar --set "$NAME" label="$INFO"
      fi
    '';
  };

  xdg.configFile."sketchybar/plugins/clock.sh" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash
      sketchybar --set "$NAME" label="$(date '+%a %b %d  %H:%M')"
    '';
  };

  xdg.configFile."sketchybar/plugins/battery.sh" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash
      PERCENTAGE="$(pmset -g batt | grep -Eo "\d+%" | cut -d% -f1)"
      CHARGING="$(pmset -g batt | grep 'AC Power')"
      if [ -z "$PERCENTAGE" ]; then exit 0; fi
      ICON="󰁹"
      [ -n "$CHARGING" ] && ICON="󰂄"
      sketchybar --set "$NAME" icon="$ICON" label="''${PERCENTAGE}%"
    '';
  };

  xdg.configFile."sketchybar/plugins/volume.sh" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash
      if [ "$SENDER" = "volume_change" ]; then
        sketchybar --set "$NAME" icon="󰕾" label="''${INFO}%"
      fi
    '';
  };
}
