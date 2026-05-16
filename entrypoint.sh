#!/bin/bash
# ============================================================================
#  entrypoint.sh · Arranca VNC + noVNC y mantiene vivo el contenedor
# ============================================================================
set -e

# Configura la contraseña de VNC desde la variable de entorno
# (permite cambiarla al arrancar: `docker run -e VNC_PASSWORD=otra ...`)
mkdir -p "$HOME/.vnc"
echo "$VNC_PASSWORD" | vncpasswd -f > "$HOME/.vnc/passwd"
chmod 600 "$HOME/.vnc/passwd"

# Limpia restos de sesiones VNC previas (necesario si el contenedor reinicia)
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1 2>/dev/null || true

# Lanza el servidor VNC en display :1 (puerto 5901)
vncserver :1 \
    -geometry "$VNC_GEOMETRY" \
    -depth 24 \
    -localhost no \
    -SecurityTypes VncAuth

# Lanza noVNC: sirve la web en 6080 y proxea WebSockets al VNC :1
websockify --web=/usr/share/novnc 6080 localhost:5901 &

# Banner amistoso en los logs
cat <<EOF

============================================================
  ARGoS Swarm Robotics Lab — Ready

  Abre en tu navegador:
      http://localhost:6080/vnc.html

  Contraseña VNC: $VNC_PASSWORD

  Para correr una simulación, en una terminal del escritorio:
      cd ~/swarm_robotics/sandbox
      argos3 -c sandbox.argos
============================================================

EOF

# Mantiene vivo el contenedor mostrando el log de VNC
exec tail -F "$HOME/.vnc/"*.log
