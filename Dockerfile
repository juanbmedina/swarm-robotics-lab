# ============================================================================
#  Dockerfile · ARGoS3 Swarm Robotics Lab (Ubuntu 20.04 + noVNC) — v2
# ============================================================================
#  Imagen lista para usar: incluye ARGoS3 ya compilado a partir del código
#  fuente del curso. El estudiante solo arranca el contenedor y puede correr
#  las simulaciones inmediatamente — no requiere instalar nada manualmente.
#
#  IMPORTANTE — antes de hacer `docker build`:
#  Coloca `course_materials.tar.xz` en el mismo directorio que este
#  Dockerfile. Su contenido se usa solo durante el build y NO queda en la
#  imagen final.
# ============================================================================

FROM ubuntu:20.04

LABEL maintainer="Swarm Robotics Course"
LABEL description="Ubuntu desktop in browser with ARGoS3 pre-installed"

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=America/Bogota
ENV LANG=en_US.UTF-8

# ---------------------------------------------------------------------------
# 1. Sistema base + escritorio ligero + stack VNC/noVNC
# ---------------------------------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
        xfce4 xfce4-terminal \
        dbus-x11 \
        tigervnc-standalone-server tigervnc-common \
        novnc websockify \
        mousepad thunar \
        sudo wget curl git ca-certificates locales nano \
        xz-utils \
    && locale-gen en_US.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------------------------
# 2. Dependencias para compilar ARGoS (y los plugins del estudiante)
# ---------------------------------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential cmake pkg-config \
        libfreeimage-dev libfreeimageplus-dev \
        qt5-default \
        freeglut3-dev libxi-dev libxmu-dev \
        liblua5.3-dev lua5.3 \
        doxygen graphviz libgraphviz-dev \
        asciidoc xsltproc docbook-xml docbook-xsl libxml2-utils \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------------------------
# 3. Compilación de ARGoS3 + plugins del proyecto de foraging
# ---------------------------------------------------------------------------
#  Se extrae course_materials.tar.xz, se compila ARGoS instalándolo en
#  /opt/argos3-dist, luego se compilan los plugins del foraging dejando los
#  .so en /opt/foraging-plugins. Se borra todo el origen al final.
#  Ambos paths viven fuera de /home/student para que el volumen del
#  estudiante no los oculte en tiempo de ejecución.
COPY course_materials.tar.xz /tmp/

RUN cd /tmp \
    && tar -xf course_materials.tar.xz \
    # --- 3a. Compilar e instalar ARGoS ---
    && cd swarm_robotics/argos3/build \
    && cmake -DCMAKE_INSTALL_PREFIX=/opt/argos3-dist \
             -DCMAKE_BUILD_TYPE=Release \
             -DARGOS_INSTALL_LDSOCONF=OFF \
             -DARGOS_DOCUMENTATION=OFF \
             ../src \
    && make -j"$(nproc)" \
    && make install \
    # --- 3b. Compilar los plugins del proyecto de foraging ---
    # Estos plugins (loop functions del experimento) son código del marco
    # que el estudiante no modifica, así que tiene sentido pre-compilarlos.
    && export PATH=/opt/argos3-dist/bin:$PATH \
    && export PKG_CONFIG_PATH=/opt/argos3-dist/lib/pkgconfig \
    && export ARGOS_PLUGIN_PATH=/opt/argos3-dist/lib/argos3 \
    && mkdir -p /tmp/swarm_robotics/foraging/build \
    && cd /tmp/swarm_robotics/foraging/build \
    && cmake ../src \
    && make -j"$(nproc)" \
    && mkdir -p /opt/foraging-plugins \
    && find . -name "*.so" -exec cp -v {} /opt/foraging-plugins/ \; \
    # --- 3c. Limpieza ---
    && cd / \
    && rm -rf /tmp/course_materials.tar.xz /tmp/swarm_robotics

# Registrar las librerías de ARGoS en el linker dinámico
RUN echo "/opt/argos3-dist/lib/argos3" > /etc/ld.so.conf.d/argos3.conf \
    && ldconfig

# Variables de entorno a nivel de imagen (visibles para todos los usuarios):
#   - PATH para encontrar el binario `argos3`
#   - PKG_CONFIG_PATH para que cmake encuentre los .pc al compilar
#   - ARGOS_PLUGIN_PATH para que ARGoS cargue sus plugins + los del foraging
ENV PATH=/opt/argos3-dist/bin:$PATH
ENV PKG_CONFIG_PATH=/opt/argos3-dist/lib/pkgconfig
ENV ARGOS_PLUGIN_PATH=/opt/argos3-dist/lib/argos3:/opt/foraging-plugins

# ---------------------------------------------------------------------------
# 4. Usuario "student" (no root)
# ---------------------------------------------------------------------------
RUN useradd -m -s /bin/bash -G sudo,audio,video student \
    && echo "student ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers \
    && echo "student:student" | chpasswd \
    && mkdir -p /home/student/.vnc \
    && chown -R student:student /home/student/.vnc

# ---------------------------------------------------------------------------
# 5. Configuración de la sesión gráfica
# ---------------------------------------------------------------------------
COPY --chown=student:student xstartup /home/student/.vnc/xstartup
RUN chmod +x /home/student/.vnc/xstartup

# ---------------------------------------------------------------------------
# 6. Carpeta de materiales del curso (montada como volumen)
# ---------------------------------------------------------------------------
RUN mkdir -p /home/student/swarm_robotics \
    && chown -R student:student /home/student/swarm_robotics

# ---------------------------------------------------------------------------
# 7. Entrypoint
# ---------------------------------------------------------------------------
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENV VNC_PASSWORD=swarmbot
ENV VNC_GEOMETRY=1440x900

EXPOSE 5901 6080

USER student
WORKDIR /home/student
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]