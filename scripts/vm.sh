#!/usr/bin/env bash
# Run a command on the EDA VM inside the project copy, with clean open-source EDA env.
#
#   scripts/vm.sh make sim BENCH=mac_ref WAVES=1 TAG=08_参考MAC流程测试
#
# 1. push sources (Makefile rtl tb model flow scripts) to $VM_HOST:~/$VM_DIR
# 2. run the command there (env from /opt/eda-open/env.sh, not the Cadence login env)
# 3. pull outputs/evidence/ back (never deletes local evidence)
set -euo pipefail
HOST=${VM_HOST:-sim-vm}
RDIR=${VM_DIR:-sa_proj}
ROOT=$(cd "$(dirname "$0")/.." && pwd)

ssh "$HOST" "mkdir -p ~/$RDIR/outputs/evidence"
for d in rtl tb model flow scripts formal; do
  rsync -az --delete --exclude '__pycache__' "$ROOT/$d/" "$HOST:$RDIR/$d/"
done
rsync -az "$ROOT/Makefile" "$HOST:$RDIR/Makefile"

status=0
if [ $# -gt 0 ]; then
  # shellcheck disable=SC2029
  ssh "$HOST" "source /opt/eda-open/env.sh && cd ~/$RDIR && $(printf '%q ' "$@")" || status=$?
fi
rsync -az --exclude=/INDEX.md "$HOST:$RDIR/outputs/evidence/" "$ROOT/outputs/evidence/"
python3 "$ROOT/scripts/evidence_index.py"
exit $status
