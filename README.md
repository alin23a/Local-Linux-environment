# Local-Linux-environment

A single Dockerfile that spins up a minimal Alpine Linux sandbox you can SSH into from macOS or Windows. Useful for testing, learning Linux, or running quick experiments without polluting your host machine.

## What's inside

- **Alpine Linux** (~5 MB base)
- **SSH server** with password and public-key auth
- **A `devuser` account** with passwordless sudo
- **Common CLI tools**: bash, git, curl, wget, vim, nano, htop, tree, net-tools
- **Exposed ports**: `22` (SSH), `8080`, `3165`

## Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running
- An SSH client (pre-installed on macOS and Windows 10+)

## Quick start

### macOS

Open Terminal and `cd` into the folder containing the `Dockerfile`:

```bash
cd path/to/Local-Linux-environment
```

Build the image:

```bash
docker build -t local-env .
```

Run the container:

```bash
docker run -d --name local-env \
  -p 2222:22 \
  -p 8080:8080 \
  -p 3165:3165 \
  local-env
```

SSH into it:

```bash
ssh devuser@localhost -p 2222
# password: devpass
```

### Windows

Open **PowerShell** and `cd` into the folder containing the `Dockerfile`:

```powershell
cd path\to\Local-Linux-environment
```

Build the image:

```powershell
docker build -t local-env .
```

Run the container (note the backtick `` ` `` for line continuation in PowerShell):

```powershell
docker run -d --name local-env `
  -p 2222:22 `
  -p 8080:8080 `
  -p 3165:3165 `
  local-env
```

Or as a single line in Command Prompt:

```cmd
docker run -d --name local-env -p 2222:22 -p 8080:8080 -p 3165:3165 local-env
```

SSH into it:

```powershell
ssh devuser@localhost -p 2222
# password: devpass
```

## Default credentials

| User      | Password   | Sudo |
|-----------|------------|------|
| `devuser` | `devpass`  | yes (passwordless) |
| `root`    | `rootpass` | n/a  |

Change these in the Dockerfile before using anywhere beyond local development.

## Opening additional ports

Stop and remove the container, then re-run with extra `-p HOST:CONTAINER` flags:

```bash
docker stop local-env && docker rm local-env
docker run -d --name local-env -p 2222:22 -p 8080:8080 -p 3165:3165 -p 5000:5000 local-env
```

To expose a range:

```bash
-p 9000-9010:9000-9010
```

## Optional: friendly SSH alias

Skip typing `ssh devuser@localhost -p 2222` every time.

### macOS / Linux

Edit `~/.ssh/config`:

```
Host local-env
    HostName localhost
    Port 2222
    User devuser
    IdentityFile ~/.ssh/id_ed25519
    ForwardX11 no
    ForwardAgent no
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null
    LogLevel ERROR
```

Then:

```bash
ssh local-env
```

### Windows

Edit `C:\Users\<you>\.ssh\config` (create the `.ssh` folder if it doesn't exist). Same content as above, with the `IdentityFile` path adjusted:

```
Host local-env
    HostName localhost
    Port 2222
    User devuser
    IdentityFile C:\Users\<you>\.ssh\id_ed25519
    StrictHostKeyChecking no
    UserKnownHostsFile NUL
    LogLevel ERROR
```

Then:

```powershell
ssh local-env
```

## Using SSH key authentication (no password prompts)

Generate a key on your host if you don't have one:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -N ""
```

Copy it into the container:

```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub -p 2222 devuser@localhost
```

To make the key survive container rebuilds, drop your public key next to the `Dockerfile` as `authorized_keys` and add this before `EXPOSE` in the Dockerfile:

```dockerfile
COPY authorized_keys /home/devuser/.ssh/authorized_keys
RUN chown -R devuser:devuser /home/devuser/.ssh && \
    chmod 700 /home/devuser/.ssh && \
    chmod 600 /home/devuser/.ssh/authorized_keys
```

## Persisting your work

By default, files inside the container disappear when it's removed. Mount a host folder into the workspace to keep your work:

**macOS / Linux:**
```bash
docker run -d --name local-env \
  -v "$(pwd)/workspace":/home/devuser/workspace \
  -p 2222:22 -p 8080:8080 -p 3165:3165 \
  local-env
```

**Windows PowerShell:**
```powershell
docker run -d --name local-env `
  -v "${PWD}\workspace:/home/devuser/workspace" `
  -p 2222:22 -p 8080:8080 -p 3165:3165 `
  local-env
```

## Useful commands

```bash
docker ps                       # see running containers
docker stop local-env           # stop the container
docker start local-env          # start it again
docker rm -f local-env          # remove it
docker logs local-env           # view sshd logs
docker exec -it local-env bash  # jump in without SSH
```

## License

MIT