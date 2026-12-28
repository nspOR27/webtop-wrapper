#!/usr/bin/env bash

set -euo pipefail

if [[ ! -d ~/.cloudshell ]]; then
  mkdir -p ~/.cloudshell
  touch ~/.cloudshell/no-apt-get-warning
fi

if ! command -v btop >/dev/null 2>&1; then
  sudo apt-get update && sudo apt-get install -y btop
fi

DOCKER_HOME="$HOME/userdata"

echo "Creating docker home directory for persistent data"
if [[ ! -d $DOCKER_HOME ]]; then
  mkdir -p $DOCKER_HOME
fi

docker run -d \
  --name=webtop \
  -e PUID=1000 \
  -e PGID=1000 \
  -e TZ=Etc/UTC \
  -p 8080:3000 \
  -p 3001:3001 \
  -v "$DOCKER_HOME":/config \
  --shm-size="1gb" \
  --restart unless-stopped \
  lscr.io/linuxserver/webtop:debian-kde

echo "Wait for container starting up..."
until docker exec webtop test -d /config 2>/dev/null; do
  sleep 2
done

docker exec -e DEBIAN_FRONTEND=noninteractive webtop sh -lc '
  set -e
  apt-get update && apt-get install -y --no-install-recommends ark unrar curl ca-certificates
  curl -fsSL -o /tmp/mdm.deb "https://github.com/anefzaoui/misterdownloadmanager/releases/download/v0.6.1/MisterDownloadManager-0.6.1-linux-x86_64.deb"
  apt-get install -y --no-install-recommends /tmp/mdm.deb
  rm -f /tmp/mdm.deb && apt-get clean && rm -rf /var/lib/apt/lists/*
'

docker exec -u abc webtop /config/.local/bin/proot-apps install braveorigin

echo "Writing to startup file..."
cat <<'EOF' > $HOME/setup-webtop.sh
#!/usr/bin/env bash
set -euo pipefail

if [[ ! -d ~/.cloudshell ]]; then
  mkdir -p ~/.cloudshell
  touch ~/.cloudshell/no-apt-get-warning
fi

if ! command -v btop >/dev/null 2>&1; then
  sudo apt-get update && sudo apt-get install -y btop
fi

docker run -d \
  --name=webtop \
  -e PUID=1000 \
  -e PGID=1000 \
  -e TZ=Etc/UTC \
  -p 8080:3000 \
  -p 3001:3001 \
  -v "$HOME/userdata/.config":/config/.config \
  -v "$HOME/userdata/proot-apps":/config/proot-apps \
  -v "$HOME/userdata/.local":/config/.local \
  --shm-size="1gb" \
  --restart unless-stopped \
  lscr.io/linuxserver/webtop:debian-kde

echo "Wait for container starting up..."
until docker exec webtop test -d /config 2>/dev/null; do
  sleep 2
done

docker exec -e DEBIAN_FRONTEND=noninteractive webtop sh -lc '
  set -e
  apt-get update && apt-get install -y --no-install-recommends ark unrar curl ca-certificates
  curl -fsSL -o /tmp/mdm.deb "https://github.com/anefzaoui/misterdownloadmanager/releases/download/v0.6.1/MisterDownloadManager-0.6.1-linux-x86_64.deb"
  apt-get install -y --no-install-recommends /tmp/mdm.deb
  rm -f /tmp/mdm.deb && apt-get clean && rm -rf /var/lib/apt/lists/*
'

docker exec -u abc webtop sh -lc '
  echo "export PATH=$PATH:$HOME/.local/bin" > /tmp/path.tmp
  cat /tmp/path.tmp /config/.bashrc > /tmp/bashrc.tmp
  rm /config/.bashrc
  mv /tmp/bashrc.tmp /config/.bashrc
  rm -f /tmp/path.tmp /tmp/bashrc.tmp
'

docker exec -u abc webtop /config/.local/bin/proot-apps install braveorigin
btop
EOF
chmod +x $HOME/setup-webtop.sh

btop
