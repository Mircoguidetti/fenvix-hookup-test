#!/usr/bin/env bash
# Block D amendment 1, D3: a GitHub-hosted job set up as a fenvix machine for the services signal. The wrapper, its
# matcher, the snapshot and the job-started hook come from fenvix-app claude/hookup-build 9ca7b9b (public), pinned.
# A hosted runner runs no job hook, so this step writes the baseline itself, as fenvix-job-started.sh does at job
# start; on a hosted runner `services:` containers are already up at this point (on our machine the hook runs first).
# fenvix-run is a STUB that prints the FENVIX_JOB_SERVICES it receives: this probe measures the signal, not the engine.
# The stub carries the engine's marker `def service_job_exempt(` (the engine fix C2), the D0 gate.
set -euo pipefail
FX="$HOME/fx"; OPT="$HOME/opt-fenvix/bin"
mkdir -p "$FX/bin" "$OPT"
git clone -q --filter=blob:none --no-checkout https://github.com/Mircoguidetti/fenvix-app.git /tmp/app
git -C /tmp/app fetch -q origin 9ca7b9bc6099484630d20d5c1ef9603763009140
git -C /tmp/app -c advice.detachedHead=false checkout -q 9ca7b9bc6099484630d20d5c1ef9603763009140 -- infra/github-app/lib/runner/files
F=/tmp/app/infra/github-app/lib/runner/files
install -m 755 "$F/fenvix-bash" "$F/fenvix-step" "$F/fenvix-listeners" "$F/fenvix-job-started.sh" "$F/fenvix-job-completed.sh" "$OPT/"
ln -sfn "$OPT/fenvix-bash" "$FX/bin/bash"
cat >"$FX/bin/fenvix-run" <<'STUB'
#!/bin/sh
: <<'AUDITED'
_AUDITED_RUNTIMES = ("cpython3.12", "cpython3.13", "cpython3.14", "node22", "node24", "node26")  # AUDITED_RUNTIMES
def service_job_exempt(meta: dict, cache_off: bool) -> bool:
AUDITED
echo "[probe] fenvix-run (stub) received FENVIX_JOB_SERVICES=${FENVIX_JOB_SERVICES-<unset>}"
STUB
chmod 755 "$FX/bin/fenvix-run"
RUNNER_TEMP="$RUNNER_TEMP" HOME="$HOME" bash "$OPT/fenvix-job-started.sh"
echo "baseline: $(wc -l <"$RUNNER_TEMP/fenvix-listeners.base") rows"; cat "$RUNNER_TEMP/fenvix-listeners.base"
echo "$FX/bin" >>"$GITHUB_PATH"
{ echo "FENVIX_HOME=$FX"; echo "FENVIX_DOCKER_SOCKET=unix:///var/run/docker.sock"
  echo "FENVIX_TEST_STEPS_B64=$(cat probe/steps-signal.b64)"; } >>"$GITHUB_ENV"
