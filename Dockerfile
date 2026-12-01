FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
      xfce4 xfce4-terminal dbus-x11 xvfb x11vnc novnc websockify \
      adwaita-icon-theme fonts-dejavu-core ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash user \
 && mkdir -p /tmp/.X11-unix && chmod 1777 /tmp/.X11-unix \
 && echo '<meta http-equiv="refresh" content="0;url=vnc.html?autoconnect=1&resize=scale">' > /usr/share/novnc/index.html

COPY start.sh /start.sh

USER user
WORKDIR /home/user
ENV DISPLAY=:99 PORT=10000
EXPOSE 10000
CMD ["bash", "/start.sh"]
