#stty intr ""
#stty quit ""
#stty susp undef

${DISTRO:="ubuntu"}
${DESKTOP_UI:="xfce"}

container_name="webtop-${DISTRO}-${DESKTOP_UI}"

DOCKER_HOME="$HOME/webtop"

clear

echo "Creating docker home directory for persistent Data"

if [[ ! -d $DOCKER_HOME ]]; then
  mkdir -p $DOCKER_HOME
fi

echo "Creating container '${container_name}' ..."
sudo docker run -d \
  --name="$container_name" \
  -e PUID=0 \
  -e GID=0 \
  -e TZ=Etc/UTC \
  -p 3000:3000 \
  -p 3001:3001 \
  -v ${DOCKER_HOME}/.config:/config/.config \
  --shm-size="1gb" \
  -e SELKIES_UI_SIDEBAR_SHOW_GAMEPADS="false" \
  -e SELKIES_UI_SIDEBAR_SHOW_APPS="false" \
  -e SELKIES_AUDIO_ENABLED="false" \
  -e SELKIES_MICROPHONE_ENABLED="false" \
  -e SELKIES_GAMEPAD_ENABLED="false" \
  -e SELKIES_ENCODER="x264enc-striped" \
  -e SELKIES_USE_CPU="true" \
  lscr.io/linuxserver/webtop:${DISTRO}-${DESKTOP_UI}
