#!/bin/bash
# The full build of 26 December 2026, as it was run on a fresh rented machine (Ubuntu, root). Logs in /root/w.
# It installs git and elan. To repeat only the build, use the commands in the README.
exec > /root/run.out 2>&1
export DEBIAN_FRONTEND=noninteractive PATH=/root/.elan/bin:$PATH
COMMIT=1ea9347698170ae6528e75cbde03d318849e7bc6
W=/root/w; mkdir -p $W
apt-get update -q >/dev/null && apt-get install -y -q software-properties-common python3 procps curl >/dev/null
add-apt-repository -y ppa:git-core/ppa >/dev/null && apt-get update -q >/dev/null && apt-get install -y -q git >/dev/null
curl -sSfL https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -o /root/elan-init.sh
sh /root/elan-init.sh -y --no-modify-path --default-toolchain leanprover/lean4:v4.36.0 >/dev/null
echo "SETUP rc=$? $(date -u +%FT%TZ) $(git --version) cpus=$(nproc) memlimit=$(cat /sys/fs/cgroup/memory.max /sys/fs/cgroup/memory/memory.limit_in_bytes 2>/dev/null | head -1)"
( while true; do echo "$(date -u +%H:%M:%S) $(ps -eo rss= | awk '{s+=$1} END {print int(s/1048576)}')G $(df -h / | awk 'NR==2{print $3}')"; sleep 30; done ) > $W/mem.log 2>&1 &
FAIL=0
s() { n=$1; shift; echo "START $n $(date -u +%FT%TZ): $*"; t0=$(date +%s); L0=$(wc -l < $W/mem.log)
  "$@" > $W/$n.log 2>&1; rc=$?
  echo "END $n rc=$rc $(( $(date +%s)-t0 ))s peak=$(tail -n +$((L0+1)) $W/mem.log | sort -k2 -h | tail -1 | cut -d' ' -f2) | $(tail -1 $W/$n.log | cut -c1-160)"
  [ $rc = 0 ] || { FAIL=1; echo "RUN_FAILED at $n"; exit 1; }; }
git clone -q https://github.com/carlok/quantum-walk-unconditional.git /root/repo && cd /root/repo && git checkout -q $COMMIT || { echo "RUN_FAILED at clone"; exit 1; }
echo "HEAD $(git rev-parse HEAD) status=[$(git status --porcelain)]"
D=OAI.NumberTheory.Transcendence.Deep.Absolute
s cache lake exe cache get
echo "OAI oleans before the build: $(find .lake/packages -path '*OAI*' -name '*.olean' | wc -l)"
s balani lake build @QuantumWalkMixing
s ye lake build @CycleUniformMixing
s projective lake build $D.PPProjective
s omega lake build $D.PPOmegaAction
s all lake build
s check lake env lean scripts/Check.lean
s checkye lake env lean scripts/CheckYe.lean
s scan python3 scripts/scan.py QuantumWalkUnconditional.lean QuantumWalkUnconditional .lake/packages/QuantumWalkMixing .lake/packages/CycleUniformMixing .lake/packages/OAIFourExp
for p in mathlib QuantumWalkMixing CycleUniformMixing OAIFourExp; do echo "PKG $p $(git -C .lake/packages/$p rev-parse HEAD) dirty=$(git -C .lake/packages/$p status --porcelain --untracked-files=no | wc -l)"; done
echo "OAI oleans after the build: $(find .lake/packages/OAIFourExp -path '*OAI*' -name '*.olean' | wc -l); repo status=[$(git status --porcelain)]"
echo "RUN_DONE $(date -u +%FT%TZ)"
