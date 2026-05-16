# Swarm Robotics Lab — Docker Image

A Docker image that provides a complete Ubuntu desktop in the browser with
ARGoS3 and the foraging project pre-compiled, ready for the swarm robotics
course practical sessions (P2.0 – P2.4).

Students get the image as a single `docker compose up` — no local
installation of Ubuntu, no compilation, no environment setup.

---

## Repository layout

```
swarm-robotics-lab/
├── Dockerfile                 ← image definition
├── docker-compose.yml         ← for local testing as you develop
├── entrypoint.sh              ← container startup (VNC + noVNC)
├── xstartup                   ← XFCE launcher inside VNC session
├── README.md                  ← this file (for you, the instructor)
├── course_materials.tar.xz    ← course archive (NOT committed to git)
└── students_folder/
    ├── docker-compose.yml     ← what students download (uses Docker Hub image)
    └── README.md              ← instructions for students
```

`course_materials.tar.xz` must sit next to the `Dockerfile` at build time
because the Dockerfile copies it in and compiles ARGoS from its contents.
**Don't commit it to the repo** (it's large and changes between course
editions); host it separately (Google Drive, university file server, GitHub
Release) and point students to the download link in `students_folder/README.md`.

---

## What's inside the image

The build process compiles and installs:

- **ARGoS3** simulator (from `course_materials.tar.xz` → `argos3/`) →
  installed to `/opt/argos3-dist/`
- **Foraging project plugins** (loop functions for the P2.4 project) →
  compiled to `/opt/foraging-plugins/`

Both locations are exposed via environment variables (`PATH`,
`ARGOS_PLUGIN_PATH`, `PKG_CONFIG_PATH`), so any user inside the container
can just run `argos3 -c whatever.argos` from anywhere.

At runtime, the student's working files (Lua scripts, .argos configs,
foraging Lua controllers) live in a volume mount at
`/home/student/swarm_robotics/`, which they edit from their host machine
with any editor.

---

## Prerequisites

- Docker Desktop (Windows/macOS) or Docker Engine + `docker compose` plugin
  (Linux).
- A Docker Hub account if you want to publish.
- ~10 GB of free disk space for the build cache.
- `course_materials.tar.xz` from the course materials.

---

## Build the image

Drop `course_materials.tar.xz` next to the `Dockerfile`, then:

```bash
docker compose build
```

Or directly:

```bash
docker build -t YOUR_USERNAME/argos-swarm-lab:v2.0 \
             -t YOUR_USERNAME/argos-swarm-lab:latest .
```

Replace `YOUR_USERNAME` with your Docker Hub username. First build takes
20–30 minutes (compiling ARGoS from source + foraging plugins).
Subsequent builds reuse cached layers and are much faster.

---

## Test locally

```bash
docker compose up
```

Open `http://localhost:6080/vnc.html` in a browser, enter password
`swarmbot`, and you should land on the Ubuntu desktop. Open a terminal
inside and verify:

```bash
argos3 -v                                   # should print the ARGoS version
cd ~/swarm_robotics/sandbox
argos3 -c sandbox.argos                     # should open the simulator
cd ~/swarm_robotics/foraging
argos3 -c foraging.argos                    # should run with pre-built plugins
```

If all three work, the image is good to publish.

---

## Publish to Docker Hub

```bash
docker login

docker push YOUR_USERNAME/argos-swarm-lab:v2.0
docker push YOUR_USERNAME/argos-swarm-lab:latest
```

Then go to `hub.docker.com` → your repository → **Settings** → set
**Visibility** to **Public** so students can pull without authentication.

---

## Distribute to students

Students only need the contents of `students_folder/` plus the
`course_materials.tar.xz`. They don't need this Dockerfile or any of the
other build files.

Before publishing, edit `students_folder/docker-compose.yml` and replace
the placeholder image reference with your actual Docker Hub path
(e.g., `YOUR_USERNAME/argos-swarm-lab:v2.0`).

Then upload everything (this repo + a download link for the tar.xz) to a
place students can access — GitHub, your course site, etc.

---

## Versioning workflow

When you make changes to the image (new course version, bug fixes, new
dependencies):

1. Edit the `Dockerfile`.
2. Rebuild with a new version tag:
   ```bash
   docker build -t YOUR_USERNAME/argos-swarm-lab:v2.1 \
                -t YOUR_USERNAME/argos-swarm-lab:latest .
   ```
3. Push both tags:
   ```bash
   docker push YOUR_USERNAME/argos-swarm-lab:v2.1
   docker push YOUR_USERNAME/argos-swarm-lab:latest
   ```
4. Update `students_folder/docker-compose.yml` to point at `:v2.1`.
5. Tell students to run `docker compose pull && docker compose up -d
   --force-recreate` to get the new version.

**Why bump versions instead of just overwriting `latest`?** A student who
joined last semester may want to keep using `v2.0` for consistency. Pinning
a version protects them from your changes mid-course.

---

## Troubleshooting

**`make install` fails looking for documentation files.**
ARGoS's install rules sometimes expect artifacts that the build doesn't
generate. The Dockerfile already includes `touch argos3.1.gz` and
`mkdir -p doc/api/standalone` as safeguards. If a new error appears in the
same family, add a similar placeholder before `make install`.

**Build appears to do nothing.**
If `docker compose build` returns instantly without output, you probably
have an older `docker-compose.yml` without a `build:` directive. Use
`docker build` directly instead.

**`course_materials.tar.xz` not found.**
Make sure the file is in the same directory as the `Dockerfile`, with the
exact filename. Docker only sees files under the build context.

---

## Maintainer notes

- The image installs ARGoS to `/opt/argos3-dist/` rather than
  `/usr/local/`. This avoids conflict with the student's volume-mounted
  `~/swarm_robotics/` directory.
- All environment variables are set at the image level (`ENV` in the
  Dockerfile), so students don't need to source any scripts before
  running `argos3`.
- The container runs as a non-root user `student` (uid 1000). On Linux
  hosts, volume-mounted files should be writable by uid 1000 or the
  student won't be able to save edits.
