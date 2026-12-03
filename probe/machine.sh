#!/usr/bin/env bash
# A fenvix runner machine's job-side setup, on a GitHub-hosted job (block D probes P1-P3): detjs built from
# fenvix-engine-cli 028dfbf, fenvix-run, and the bash wrapper, matcher and job-completed hook of fenvix-app
# claude/hookup-build 7c6d0ed, as install.sh installs them. $FENVIX_HOME/bin goes first on the job's PATH through
# GITHUB_PATH (on our machines: the runner's .env PATH; this session cannot register a self-hosted runner).
set -euo pipefail
FX="$HOME/fx"; OPT="$HOME/opt-fenvix/bin"
mkdir -p "$FX/bin" "$FX/detjs" "$FX/cache" "$OPT" "$HOME/spool"
git clone -q https://github.com/Mircoguidetti/fenvix-engine-cli.git /tmp/engine
git -C /tmp/engine -c advice.detachedHead=false checkout -q 028dfbf65a8e65f18731ec7e234d77cbc7e4e73f
(cd /tmp/engine && node node/scripts/build.js >/tmp/detjs-build.log 2>&1) || { tail -30 /tmp/detjs-build.log; exit 1; }
cp -R /tmp/engine/node/bin /tmp/engine/node/src /tmp/engine/node/package.json /tmp/engine/node/detjs.linux-x64.node "$FX/detjs/"
chmod 755 "$FX/detjs/bin/detjs.js"; ln -sfn "$FX/detjs/bin/detjs.js" "$FX/bin/detjs"
install -m 755 /tmp/engine/runner/fenvix-run "$FX/bin/fenvix-run"
git clone -q --filter=blob:none --no-checkout https://github.com/Mircoguidetti/fenvix-app.git /tmp/app
git -C /tmp/app fetch -q origin 7c6d0eddc67331be36a3bdf06063e026d77326df
F=/tmp/app/infra/github-app/lib/runner/files
git -C /tmp/app -c advice.detachedHead=false checkout -q 7c6d0eddc67331be36a3bdf06063e026d77326df -- infra/github-app/lib/runner/files
install -m 755 "$F/fenvix-bash" "$F/fenvix-step" "$F/fenvix-job-completed" "$OPT/"
ln -sfn "$OPT/fenvix-bash" "$FX/bin/bash"
echo "$FX/bin" >>"$GITHUB_PATH"
{ echo "FENVIX_HOME=$FX"; echo "FENVIX_CACHE_ROOT=$FX/cache"; echo "FENVIX_SPOOL=$HOME/spool"
  echo "FENVIX_TEST_STEPS_B64=$(cat probe/steps-wrapped.b64)"; } >>"$GITHUB_ENV"
echo "detjs $("$FX/bin/detjs" --version); wrapper: $FX/bin/bash -> $(readlink "$FX/bin/bash")"
