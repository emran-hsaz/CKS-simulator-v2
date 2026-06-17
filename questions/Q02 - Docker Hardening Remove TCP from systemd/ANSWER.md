# Answer — Docker Hardening: Remove TCP from systemd Override

## Step 1 — Find the insecure config

```bash
# The TCP flag is in the systemd override — NOT in /etc/docker/daemon.json
cat /etc/systemd/system/docker.service.d/override.conf

# Confirm TCP is listening (before fix)
ss -tlnp | grep 2375
```

## Step 2 — Remove the TCP flag from the override file

```bash
vi /etc/systemd/system/docker.service.d/override.conf
```

Change from:
```ini
[Service]
ExecStart=
ExecStart=/usr/bin/dockerd -H fd:// -H tcp://0.0.0.0:2375 --containerd=/run/containerd/containerd.sock
```

To:
```ini
[Service]
ExecStart=
ExecStart=/usr/bin/dockerd -H fd:// --containerd=/run/containerd/containerd.sock
```

## Step 3 — Remove dockuser from docker group

```bash
gpasswd -d dockuser docker
```

## Step 4 — Reload systemd and restart Docker

```bash
systemctl daemon-reload
systemctl restart docker
```

## Step 5 — Verify

```bash
# TCP port must be gone
ss -tlnp | grep 2375   # no output = correct

# dockuser must not be in docker group
id dockuser            # should NOT show 'docker'

# Docker must still work
systemctl is-active docker
docker ps
```

## Key Concepts

- **The tricky part**: the config is in the **systemd service override file**, not in `/etc/docker/daemon.json`
- Always check both locations: `systemctl cat docker` shows the full effective config
- `-H tcp://0.0.0.0:2375` = unauthenticated Docker API exposed to all interfaces — critical vulnerability
- `ExecStart=` (blank) before the real ExecStart = clears the default value first (systemd syntax)
- After editing systemd unit files you **must** run `systemctl daemon-reload` before restart

## 📚 Documentation

- https://docs.docker.com/engine/security/protect-access/
- https://docs.docker.com/config/daemon/systemd/
- https://www.freedesktop.org/software/systemd/man/systemd.service.html
