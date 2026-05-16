# Swarm Robotics Lab — Student Setup

A ready-to-use lab environment for the swarm robotics practical sessions.
You get a full Ubuntu desktop with ARGoS3 pre-installed, accessible from
any web browser. **Works the same on Windows, macOS, and Linux.**

You don't install Ubuntu, ARGoS, or anything else manually — it all lives
inside a Docker container.

---

## What you need

1. **Docker Desktop** installed on your computer.
   - Windows / macOS: https://www.docker.com/products/docker-desktop/
   - Linux: install `docker` and the `docker-compose` plugin from your distro.
2. The **`course_materials.tar.xz`** file (download link provided by your
   instructor).
3. About **6 GB of free disk space**.

> **Windows note:** Docker Desktop requires WSL2. The installer usually
> takes care of this for you.

---

## Setup (one time)

Create a working folder for the lab and arrange it like this:

```
swarm-robotics-lab/
├── docker-compose.yml
└── course_materials/
    └── swarm_robotics/
        ├── sandbox/
        ├── obstacle_avoidance/
        ├── aggregation/
        ├── pattern_formation/
        └── foraging/
```

Steps:

1. Put `docker-compose.yml` (this folder's file) inside `swarm-robotics-lab/`.
2. Create a subfolder named `course_materials/`.
3. Extract `course_materials.tar.xz` into `course_materials/`. The
   `swarm_robotics/` subdirectory shown above should appear automatically.

---

## First run

Open a terminal inside the `swarm-robotics-lab/` folder and run:

```bash
docker compose up
```

The first time, Docker downloads the lab image (a few GB — give it a
moment). Wait until you see this line in the terminal:

```
ARGoS Swarm Robotics Lab — Ready
```

Then open this URL in your web browser:

```
http://localhost:6080/vnc.html
```

Click **Connect** and enter the password **`swarmbot`**. You'll see an
Ubuntu desktop with ARGoS ready to use.

---

## Running an experiment

Right-click anywhere on the desktop → **Open Terminal Here**. Then type,
for example:

```bash
cd ~/swarm_robotics/sandbox
argos3 -c sandbox.argos
```

The ARGoS simulator window appears. From here you can follow the regular
course instructions.

For the foraging project (P2.4):

```bash
cd ~/swarm_robotics/foraging
argos3 -c foraging.argos
```

You don't need to compile anything — the plugins are already built into
the image.

---

## Editing your Lua scripts

The `course_materials/swarm_robotics/` folder on your computer is **the
same folder** as `~/swarm_robotics/` inside the container. That means:

- Edit `.lua` files with your favorite editor (VS Code, Sublime, etc.) on
  your computer.
- Save the file.
- Reload it in the ARGoS code editor inside the desktop (`Execute code`
  button) and run the experiment.

No copying back and forth — both views point at the same files.

---

## Daily use

The simplest way is from the **Docker Desktop** app: click the ▶ Start
button next to the `argos-swarm-lab` container, then open the browser.

From the command line:

```bash
docker compose start    # start the lab
docker compose stop     # stop it (your files are kept)
docker compose down     # remove the container (your files in course_materials/ are still kept)
```

---

## Troubleshooting

**Browser says "connection refused".**
The container is still starting. Wait 5–10 seconds and refresh.

**Simulator is slow.**
3D rendering runs in software inside Docker. Close heavy applications,
or in `docker-compose.yml` increase `shm_size` to `1gb` or `2gb`.

**Can't type accented characters (á, é, ñ).**
Inside the desktop: *Applications → Settings → Keyboard → Layout* → add
your preferred layout.

**Updating to a new version.**
If your instructor announces a new image version, run:

```bash
docker compose pull
docker compose up -d --force-recreate
```

Your work in `course_materials/` is preserved.

---

If something else doesn't work, contact your instructor with:
- Your operating system (Windows / macOS / Linux),
- The output of `docker compose ps`,
- A screenshot of any error message.
