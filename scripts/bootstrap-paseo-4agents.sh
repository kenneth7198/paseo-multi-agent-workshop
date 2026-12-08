#!/usr/bin/env bash
# ==============================================================================
# bootstrap-paseo-4agents.sh — 一鍵在 Paseo 開設全新 Workspace 並自動部署 4 個 Agents
# (1 個總指揮 Lead + 3 個專職子 Agents，且自動將 3 個子代理 ID 綁定給總指揮！)
#
# 用法：
#   npm run setup:paseo
#   bash scripts/bootstrap-paseo-4agents.sh "穿戴表演 第1組 Workshop"
# ==============================================================================

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

WKS_TITLE="${1:-穿戴表演 1控3 Workshop}"

# 自動挑選此電腦上已啟用 (available) 的最佳 Provider 組合
pick_provider() {
  local preferred="$1"
  local fallback="$2"
  local avail
  avail=$(paseo provider ls --json | node -e '
    const list = JSON.parse(require("fs").readFileSync(0, "utf8"));
    console.log(list.filter(p => p.status === "available").map(p => p.provider).join(" "));
  ')
  if [[ " $avail " == *" ${preferred%%/*} "* ]]; then
    echo "$preferred"
  elif [[ " $avail " == *" ${fallback%%/*} "* ]]; then
    echo "$fallback"
  else
    echo "${avail%% *}"
  fi
}

PROV_LEAD="${PASEO_LEAD_PROVIDER:-$(pick_provider "antigravity/gemini-4-neon" "codex")}"
PROV_HW="${PASEO_HW_PROVIDER:-$(pick_provider "antigravity/claude-sonnet-5-5" "antigravity")}"
PROV_FW="${PASEO_FW_PROVIDER:-$(pick_provider "codex" "antigravity")}"
PROV_SW="${PASEO_SW_PROVIDER:-$(pick_provider "antigravity/gemini-4-neon" "codex")}"

echo "======================================================================"
echo "  🚀 [Step 1/3] 在 Paseo 建立全新 Workspace: ${WKS_TITLE}"
echo "======================================================================"
WKS_JSON=$(paseo workspace create \
  --isolation local \
  --path "$REPO_ROOT" \
  --title "$WKS_TITLE" \
  --no-background \
  --json)

WKS_ID=$(printf '%s' "$WKS_JSON" | node -e '
  const d = JSON.parse(require("fs").readFileSync(0, "utf8"));
  console.log(d.workspaceId || d.id);
')
echo "  ✅ 新 Workspace 建立成功！ID: ${WKS_ID}"

echo ""
echo "======================================================================"
echo "  🤖 [Step 2/3] 於新 Workspace 內平行啟動 3 位專職子 Agents..."
echo "======================================================================"

A1_ID=$(paseo run -q --no-wait \
  --workspace "$WKS_ID" \
  --title "🔌 Agent 1：硬體接線診斷師 (唯讀)" \
  --provider "$PROV_HW" \
  "你是本工作區的【Agent 1：硬體接線與電氣診斷師 (嚴格唯讀模式，絕對禁止修改任何檔案)】。請閱讀 prompts/1-controls-3/01-agent1-hardware-wiring.md 與 wearable-esp32c3/KIT_115_1_COMPONENT_WIRING_ATLAS.md，並執行一次 node hw-bridge/hw_doctor.js --scan 檢查 USB 連接埠，簡短回覆『Agent 1 就緒待命』即可結束。")
echo "  • Agent 1 (硬體診斷師) 已建立 -> ID: ${A1_ID} (${PROV_HW})"

A2_ID=$(paseo run -q --no-wait \
  --workspace "$WKS_ID" \
  --title "⚡ Agent 2：ESP32-C3 韌體感測師" \
  --provider "$PROV_FW" \
  "你是本工作區的【Agent 2：ESP32-C3 韌體與感測訊號工程師】。請閱讀 prompts/1-controls-3/02-agent2-esp32c3-firmware.md 並確認 hw-bridge/ 下三支 .ino 韌體範本存在（課前報到暫不修改檔案），簡短回覆『Agent 2 就緒待命』即可結束。")
echo "  • Agent 2 (C3 韌體師)  已建立 -> ID: ${A2_ID} (${PROV_FW})"

A3_ID=$(paseo run -q --no-wait \
  --workspace "$WKS_ID" \
  --title "🎭 Agent 3：舞台 OSC 橋接師" \
  --provider "$PROV_SW" \
  "你是本工作區的【Agent 3：舞台軟體與 OSC 橋接師】。請閱讀 prompts/1-controls-3/03-agent3-stage-software-bridge.md 並執行一次 npm run test:bridge 驗證 OSC :7000 雙向通路（暫不修改檔案），簡短回覆『Agent 3 就緒待命』即可結束。")
echo "  • Agent 3 (OSC 橋接師) 已建立 -> ID: ${A3_ID} (${PROV_SW})"

echo ""
echo "======================================================================"
echo "  👑 [Step 3/3] 建立主控總指揮 Agent 並綁定 3 位子代理控制權..."
echo "======================================================================"

LEAD_ID=$(paseo run -q --no-wait \
  --workspace "$WKS_ID" \
  --title "👑 總指揮：軟硬體整合 Lead (1控3)" \
  --provider "$PROV_LEAD" \
  "你是本工作區【${WKS_TITLE}】的【👑 總指揮 Lead Integrator (1 主控 Agent)】。
請閱讀 prompts/1-controls-3/00-commander-lead.md，並記住你旗下已建立好的 3 位專職子 Agents（當使用者選定題目時，請直接用 Paseo MCP send_agent_prompt 調度這三個 agentId 協同作業）：
- Agent 1（硬體接線診斷師・唯讀）: agentId = ${A1_ID}
- Agent 2（ESP32-C3 韌體感測師）: agentId = ${A2_ID}
- Agent 3（舞台 OSC 橋接師）    : agentId = ${A3_ID}

目前為開工報到（暫不修改檔案、不呼叫子代理）：請列出你旗下 3 位代理的分工，並列出【三大生理探測案例】與【六道 ESP-NOW 雙人多合一題目】，邀請我們這組選題與設定 GROUP_ID 即可開工！")
echo "  • 👑 總指揮 Lead 已建立 -> ID: ${LEAD_ID} (${PROV_LEAD})"

echo ""
echo "======================================================================"
echo "  🎉 完成！請打開 Paseo 左側欄點擊進入：【${WKS_TITLE}】(${WKS_ID})"
echo "     裡面 4 個 Agents 已全數部署就緒，點開【👑 總指揮】即可下令開工！"
echo "======================================================================"
