#!/bin/bash
set -e

# The desktop is on the public internet, so a password is mandatory
if [ -z "$VNC_PASSWORD" ]; then
  echo "ERROR: set the VNC_PASSWORD environment variable" >&2
  exit 1
fi

Xvfb "$DISPLAY" -screen 0 "${RESOLUTION:-1280x720x24}" -nolisten tcp &
for i in $(seq 50); do [ -S /tmp/.X11-unix/X99 ] && break; sleep 0.2; done

# Turn off window compositing to save CPU
CFG="$HOME/.config/xfce4/xfconf/xfce-perchannel-xml"
mkdir -p "$CFG"
cat > "$CFG/xfwm4.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="use_compositing" type="bool" value="false"/>
  </property>
</channel>
XML

dbus-launch --exit-with-session startxfce4 &

x11vnc -storepasswd "$VNC_PASSWORD" /tmp/vncpass >/dev/null 2>&1
x11vnc -display "$DISPLAY" -rfbauth /tmp/vncpass -localhost -rfbport 5900 \
       -forever -shared -noxdamage -quiet -wait 50 -defer 50 &

exec websockify --web /usr/share/novnc "$PORT" localhost:5900
