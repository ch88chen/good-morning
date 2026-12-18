#!/bin/bash
# 把 site/（gh-pages worktree）以單一 commit 強推，不累積歷史，repo 不會越來越大
set -euo pipefail
cd site
touch .nojekyll
git config user.name "good-morning-bot"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git checkout -q --orphan "publish-$RANDOM"
git add -A
git commit -qm "$1 ($(TZ=Asia/Taipei date '+%Y-%m-%d %H:%M'))"
# GitHub 偶發連線逾時（2026-12-19 曾卡 5 分鐘失敗）：限時 60 秒，最多重試 5 次
for i in 1 2 3 4 5; do
  if timeout 60 git -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=30 push -qf origin HEAD:gh-pages; then exit 0; fi
  echo "push 失敗（第 $i 次），20 秒後重試" >&2; sleep 20
done
exit 1
