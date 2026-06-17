# Docker Hardening — Remove TCP Exposure and Secure docker Group

## Context

The Docker daemon on this node has been configured insecurely:

1. Docker is exposed on **TCP port 2375** (unauthenticated) via a systemd override file
2. User `dockuser` has been added to the `docker` group

The systemd override file is at:
```
/etc/systemd/system/docker.service.d/override.conf
```

Current insecure content:
```ini
[Service]
ExecStart=
ExecStart=/usr/bin/dockerd -H fd:// -H tcp://0.0.0.0:2375 --containerd=/run/containerd/containerd.sock
```

## Task

**1. Remove the TCP exposure** from the systemd override file:

Edit `/etc/systemd/system/docker.service.d/override.conf` and remove the `-H tcp://0.0.0.0:2375` flag:

```ini
[Service]
ExecStart=
ExecStart=/usr/bin/dockerd -H fd:// --containerd=/run/containerd/containerd.sock
```

**2. Remove `dockuser` from the docker group:**

```bash
gpasswd -d dockuser docker
```

**3. Reload and restart Docker:**

```bash
systemctl daemon-reload
systemctl restart docker
```

## Verify

```bash
# TCP port must NOT be listening
ss -tlnp | grep 2375
# Expected: no output

# dockuser must not be in docker group
id dockuser | grep docker
# Expected: no output

# Docker must still be running
systemctl is-active docker
```
