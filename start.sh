#!/bin/bash
set -e

# The desktop is on the public internet, so a password is mandatory
if [ -z "$VNC_PASSWORD" ]; then
  echo "ERROR: set the VNC_PASSWORD environment variable" >&2
  exit 1
fi

Xvfb "$DISPLAY" -screen 0 "${RESOLUTION:-1280x720x24}" -nolisten tcp &
for i in $(seq 50); do [ -S /tmp/.X11-unix/X99 ] && break; sleep 0.2; done

dbus-launch --exit-with-session startxfce4 &

x11vnc -storepasswd "$VNC_PASSWORD" /tmp/vncpass >/dev/null 2>&1
x11vnc -display "$DISPLAY" -rfbauth /tmp/vncpass -localhost -rfbport 5900 \
       -forever -shared -noxdamage -quiet &

exec websockify --web /usr/share/novnc "$PORT" localhost:5900
