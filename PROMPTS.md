
# PROMPTS.md — Build and Deploy Artifact (Jenkins + systemd)

## Overview

- **Goal:** Extend a Jenkins CI pipeline (`Go 1.27.3`) to ship a compiled binary (`main`) to a remote host (`target`) over SSH and manage its lifecycle under `systemd` (`myapp.service`).
- **Stretch Task Chosen:** Production-quality `systemd` unit (`myapp.service` enabled, non-root `User=laborant`, `Restart=on-failure`, plus verified automatic recovery after manually killing the process).

---

## Prompt Log & Iterative Decisions

### 1. Transitioning from Background Execution (`&`) to `systemd`

- **What I asked:**
  > *"How do I ship the compiled `main` binary to `target` and keep it running after the SSH session ends without getting a direct copy-paste answer?"*
  >
- **What I decided:**
  - Initially, I considered copying `main` with `scp` and backgrounding it over SSH (`/home/laborant/main &`). However, a backgrounded SSH process risks receiving `SIGHUP` on disconnect, causes SSH sessions to hang if stdio is not redirected, and does not automatically restart on crash or reboot.
  - I decided to package the runtime configuration as a proper `systemd` unit file (`app/myapp.service`) tracked in Git alongside the Go source code.

### 2. Solving File-Locking (`Text file busy`) and Permission Boundaries

- **What I asked:**
  > *"How should I structure the `Deploy` and `Run` stages in `Jenkinsfile` so `scp` doesn't fail on a running binary and `laborant` can install a system unit without direct root SSH?"*
  >
- **What I decided & pushed back on:**
  - **Stopping before copying:** Overwriting a running Linux binary via `scp` fails with `Text file busy`. I added `sudo systemctl stop myapp.service || true` before `scp`—explicitly appending `|| true` so the pipeline does not abort on the very first run before `myapp.service` exists on `target`.
  - **Two-step unit installation:** Because `laborant` cannot `scp` directly into `/etc/systemd/system/`, the `Deploy` stage copies `myapp.service` to `/tmp/myapp.service`, and the `Run` stage uses `sudo mv` to install it into `/etc/systemd/system/myapp.service`, followed by `sudo systemctl daemon-reload`.
  - **Host key verification & credentials:** Kept `StrictHostKeyChecking=accept-new` and `IdentitiesOnly=yes` using Jenkins `withCredentials` (`credentialsId: 'target-ssh'`) rather than disabling host checking (`StrictHostKeyChecking=no`).

### 3. Fixing Declarative Pipeline Validation & Service Naming

- **What I asked:**
  > *"Why does my `Jenkinsfile` fail validation, and what needs to change to satisfy the production-quality `systemd` stretch check?"*
  >
- **What I decided:**
  - Removed a duplicate `stage('Deploy')` left over from an earlier draft and wrapped the `Run` stage's `withCredentials` block inside `steps { ... }`.
  - Renamed the unit from `app.service` to `myapp.service` to match the exact unit name expected by the automated checker.
  - Changed `sudo systemctl start myapp.service` to `sudo systemctl enable --now myapp.service` so the unit is both started immediately and marked `enabled` across reboots.

### 4. Hardening the `systemd` Unit (`app/myapp.service`)

- **What I asked:**
  > *"What directives are needed in `myapp.service` so it runs securely as a non-root user and self-heals on crash?"*
  >
- **What I decided:**
  - Set `User=laborant` under `[Service]` so the HTTP server on port `4444` runs with least privilege instead of defaulting to `root`, matching the binary location at `/home/laborant/main`.
  - Set `Restart=on-failure` and `After=network.target` so `systemd` automatically recovers the service if the process exits abnormally or receives a fatal signal.

```ini
[Unit]
Description=My Application Service
After=network.target

[Service]
ExecStart=/home/laborant/main
Restart=on-failure
User=laborant

[Install]
WantedBy=multi-user.target
```
## Verification & Self-Healing Evidence

### 1. Endpoint & Service State Checks

- Verified `curl -fsS http://target:4444/` returns the expected JSON payload:

  ```json
  {"Name":"Hello","Description":"World","University":"From Harbour.Space","Url":"target:4444"}
  ```

- Verified `systemctl is-enabled myapp.service` returns `enabled`:

  ```console
  laborant@target:~$ systemctl is-enabled myapp.service
  enabled
  ```

### 2. Manual Crash Recovery (`kill -9` + `journalctl`)

To verify `Restart=on-failure`, I manually killed the running main process on `target` (`sudo kill -9 $(pgrep main)`) and inspected `journalctl -u myapp -n 20 --no-pager`:

```console
laborant@target:~$ sudo kill -9 $(pgrep main)
laborant@target:~$ journalctl -u myapp -n 20 --no-pager
Hint: You are currently not seeing messages from other users and the system.
      Users in groups 'adm', 'systemd-journal' can see all messages.
      Pass -q to turn off this notice.
Dec 04 05:13:07 target main[10643]: Server started on port 4444
Dec 04 05:15:12 target main[10659]: Server started on port 4444
Dec 04 05:15:54 target main[10670]: Server started on port 4444
```

# Build and deploy KubernetesConceptual Explanations

### Liveness vs. Readiness Probes
* **Liveness Probe:** Controls **container restarts**. If the HTTP GET check on `:4444` fails repeatedly (for example, due to a deadlock or hung process), the `kubelet` kills and restarts the container.
* **Readiness Probe:** Controls **traffic routing**. If the HTTP GET check fails (for example, while the app is warming up or temporarily overloaded), Kubernetes removes the Pod's IP from the `Service` endpoints so clients stop sending requests to it, without restarting the container.

### Resource Requests vs. Limits
* **Neither set:** The Pod gets `BestEffort` QoS—the scheduler assumes it needs zero memory/CPU and can pack too many Pods onto one node, leading to unpredictable CPU starvation or sudden `OOMKilled` crashes under load.
* **Limits without requests:** Kubernetes automatically sets `requests` equal to `limits`. If you set a high memory limit to handle occasional spikes, the scheduler reserves that full peak amount upfront, wasting allocatable node RAM and potentially leaving new Pods stuck in `Pending`.

### Why Pod IPs Fail for Clients & What a Service Buys Us
* **Why Pod IPs are bad targets:** Pods are ephemeral; every time Jenkins deletes and recreates `myapp` on a new deployment (or when a Pod crashes and restarts), Kubernetes assigns a brand-new IP address, breaking hardcoded client connections.
* **What a Service buys you:** It provides a single, permanent virtual IP (`ClusterIP`) and internal DNS name (`myapp.default.svc.cluster.local`) that persists across Pod restarts and automatically routes traffic to whichever healthy Pods match `run: myapp`.