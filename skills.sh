#!/usr/bin/env bash
# 用 npx skills 复原 pi 的技能到 ~/.agents/skills/（pi 的原生 Agent Skills 发现路径）。
# 上游已删除/改名的技能自动跳过，不报错。
#
#   ./skills.sh            装齐
#   ./skills.sh --dry-run  只打印命令
set -uo pipefail

CLI=(npx -y skills@latest)
DEST="$HOME/.agents/skills"
DRY=0
[ "${1:-}" = "--dry-run" ] && DRY=1

# 来源 → 技能列表（依据旧机器 ~/.agents/.skill-lock.json v3）
MATTPOCOCK=(code-review codebase-design diagnosing-bugs domain-modeling
  grill-me grill-with-docs grilling handoff implement improve-codebase-architecture
  prototype research setup-matt-pocock-skills tdd to-questionnaire to-spec
  to-tickets triage wayfinder wizard wait-what)
LANGFUSE=(langfuse)
MINIMAX=(minimax-docx minimax-xlsx pptx-generator)
CHROME=(modern-web-guidance)
ALL=("${MATTPOCOCK[@]}" "${LANGFUSE[@]}" "${MINIMAX[@]}" "${CHROME[@]}")

add_repo() {
  local repo="$1"; shift
  local args=() s
  for s in "$@"; do args+=(-s "$s"); done
  echo "==> $repo（$# 个技能）"
  if [ "$DRY" = 1 ]; then
    printf '    %s ' "${CLI[@]}" add "$repo" -g -y -a pi --copy "${args[@]}"; echo
    return 0
  fi
  "${CLI[@]}" add "$repo" -g -y -a pi --copy "${args[@]}" || echo "    !! $repo 执行失败，继续下一个来源"
}

add_repo mattpocock/skills "${MATTPOCOCK[@]}"
add_repo langfuse/skills "${LANGFUSE[@]}"
add_repo MiniMax-AI/skills "${MINIMAX[@]}"
add_repo GoogleChrome/modern-web-guidance "${CHROME[@]}"

[ "$DRY" = 1 ] && { echo "==> 期望 ${#ALL[@]} 个技能"; exit 0; }

echo
echo "==> 结果"
ok=0; skipped=()
for s in "${ALL[@]}"; do
  if [ -f "$DEST/$s/SKILL.md" ]; then ok=$((ok + 1)); else skipped+=("$s"); fi
done
printf '  已安装 %d/%d\n' "$ok" "${#ALL[@]}"
if [ ${#skipped[@]} -gt 0 ]; then
  printf '  跳过（上游已删除或改名）：%s\n' "${skipped[*]}"
fi
echo "  目录 $DEST 共 $(ls -d "$DEST"/*/ 2>/dev/null | wc -l) 个，体积 $(du -sh "$DEST" 2>/dev/null | cut -f1)"
echo
echo "提示：升级用 npx -y skills@latest update -g；不要再给 ~/.pi/agent/skills/ 建符号链接（会重复发现）"
exit 0
