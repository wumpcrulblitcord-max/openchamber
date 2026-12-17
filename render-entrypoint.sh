#!/bin/sh
set -eu

DATA_ROOT="/var/data"
APP_HOME="/home/openchamber"

# One Render persistent disk stores all state that the official image normally
# keeps in ~/.config, ~/.local, ~/.ssh and ~/workspaces.
mkdir -p \
  "$DATA_ROOT/.config" \
  "$DATA_ROOT/.local" \
  "$DATA_ROOT/.ssh" \
  "$DATA_ROOT/workspaces"

link_persistent_dir() {
  name="$1"
  persistent="$DATA_ROOT/$name"
  home_path="$APP_HOME/$name"

  if [ -L "$home_path" ]; then
    return
  fi

  # Preserve any pre-existing files from the image on first initialization.
  if [ -d "$home_path" ]; then
    cp -a "$home_path/." "$persistent/" 2>/dev/null || true
    rm -rf "$home_path"
  fi

  ln -s "$persistent" "$home_path"
}

link_persistent_dir ".config"
link_persistent_dir ".local"
link_persistent_dir ".ssh"
link_persistent_dir "workspaces"

# Render mounts disks at runtime. Initialize ownership once; OpenChamber itself
# then runs as UID/GID 1000 and creates new files with the correct owner.
if [ ! -f "$DATA_ROOT/.ownership-initialized" ]; then
  chown -R 1000:1000 "$DATA_ROOT"
  touch "$DATA_ROOT/.ownership-initialized"
fi

# Run the official image entrypoint as its intended unprivileged user.
exec su -p -s /bin/sh openchamber -c \
  'exec sh /home/openchamber/openchamber-entrypoint.sh'
