#!/usr/bin/env bash
# ==============================================================================
# bootstrap-paseo-4agents.sh — 建立乾淨的「1 主控 + 3 專職」軟硬體整合多 Agents 環境
#
# 特色：
#   • 讓使用者選擇是否建立全新乾淨隔離的 Workspace (Git Worktree / Local / 現有 Workspace)
#   • 先把乾淨通用的 4 個待命 Agents 架設好，開放使用者自由向【👑 總指揮】指定任何想做的題目
#   • 內建的生理探測與 ESP-NOW 題庫 (及 GROUP_ID) 改為完全可選配，不強制綁定！
#
# 用法：
#   npm run setup:paseo                                   # 互動式詢問選擇
#   bash scripts/bootstrap-paseo-4agents.sh --worktree "我的乾淨專題 Studio"
#   bash scripts/bootstrap-paseo-4agents.sh --local    "我的 Local Studio"
#   bash scripts/bootstrap-paseo-4agents.sh --workspace <現有wks_id>
# ==============================================================================

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

MODE=""
WKS_TITLE="乾淨軟硬體整合 Studio (1控3)"
EXISTING_WKS_ID=""

if [ $# -gt 0 ]; then
  case "$1" in
    --worktree)
      MODE="1"
      WKS_TITLE="${2:-$WKS_TITLE}"
      ;;
    --local)
      MODE="2"
      WKS_TITLE="${2:-$WKS_TITLE}"
      ;;
    --workspace)
      MODE="3"
      EXISTING_WKS_ID="${2:?請提供現有 Workspace ID}"
      ;;
    *)
      MODE="1"
      WKS_TITLE="$1"
      ;;
  esac
fi

if [ -z "$MODE" ]; then
  if [ -t 0 ]; then
    echo "======================================================================"
    echo "  🚀 Paseo 軟硬體整合「1 控 3」多 Agents 環境建置選單"
    echo "======================================================================"
    echo "  [1] (預設推薦) 建立全新且乾淨隔離的 Workspace (獨立 Git Worktree) + 4 個待命 Agents"
    echo "  [2] 建立全新的 Local Workspace (共用目前目錄) + 4 個待命 Agents"
    echo "  [3] 不另開新 Workspace，直接在指定的現有 Workspace 內建立 4 個待命 Agents"
    echo "  [4] 取消退出"
    echo "----------------------------------------------------------------------"
    read -r -p "請選擇建置方式 [1/2/3/4，直接按 Enter 預設為 1]: " USER_CHOICE
    MODE="${USER_CHOICE:-1}"
    if [ "$MODE" = "4" ]; then
      echo "已取消建置。"
      exit 0
    fi
    if [ "$MODE" = "1" ] || [ "$MODE" = "2" ]; then
      read -r -p "請輸入工作區名稱 [直接按 Enter 預設為 '${WKS_TITLE}']: " INPUT_TITLE
      if [ -n "$INPUT_TITLE" ]; then
        WKS_TITLE="$INPUT_TITLE"
      fi
    elif [ "$MODE" = "3" ]; then
      paseo workspace ls
      read -r -p "請輸入目標現有 Workspace ID (如 wks_xxxx): " EXISTING_WKS_ID
    fi
  else
    MODE="1"
  fi
fi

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

echo ""
echo "======================================================================"
echo "  🚀 [Step 1/3] 準備目標 Paseo Workspace..."
echo "======================================================================"

if [ "$MODE" = "1" ]; then
  STAMP="$(date +%m%d-%H%M)"
  BRANCH_NAME="studio/clean-${STAMP}"
  WKS_JSON=$(paseo workspace create \
    --isolation worktree \
    --mode branch-off \
    --new-branch "$BRANCH_NAME" \
    --path "$REPO_ROOT" \
    --title "$WKS_TITLE" \
    --no-background \
    --json)
  WKS_ID=$(printf '%s' "$WKS_JSON" | node -e 'const d=JSON.parse(require("fs").readFileSync(0,"utf8"));console.log(d.workspaceId||d.id);')
  echo "  ✅ 全新乾淨隔離 Worktree Workspace 建立成功！ID: ${WKS_ID} (分支: ${BRANCH_NAME})"
elif [ "$MODE" = "2" ]; then
  WKS_JSON=$(paseo workspace create \
    --isolation local \
    --path "$REPO_ROOT" \
    --title "$WKS_TITLE" \
    --no-background \
    --json)
  WKS_ID=$(printf '%s' "$WKS_JSON" | node -e 'const d=JSON.parse(require("fs").readFileSync(0,"utf8"));console.log(d.workspaceId||d.id);')
  echo "  ✅ 全新 Local Workspace 建立成功！ID: ${WKS_ID}"
elif [ "$MODE" = "3" ]; then
  WKS_ID="$EXISTING_WKS_ID"
  echo "  ✅ 使用現有 Workspace ID: ${WKS_ID}"
else
  echo "未知選項: $MODE"
  exit 1
fi

echo ""
echo "======================================================================"
echo "  🤖 [Step 2/3] 部署 3 位乾淨待命的通用專職子 Agents..."
echo "======================================================================"

A1_ID=$(paseo run -q --no-wait \
  --workspace "$WKS_ID" \
  --title "🔌 Agent 1：硬體與電路診斷師 (唯讀)" \
  --provider "$PROV_HW" \
  "你是通用軟硬體整合團隊的【Agent 1：硬體與電路診斷師 (嚴格唯讀模式，禁止修改任何檔案)】。請閱讀 prompts/1-controls-3/01-agent1-hardware-wiring.md 與 wearable-esp32c3/KIT_115_1_COMPONENT_WIRING_ATLAS.md 備用，並執行一次 node hw-bridge/hw_doctor.js --scan 檢查 USB 連接埠，簡短回覆『Agent 1 乾淨環境就緒，等待總指揮派工』即可結束。")
echo "  • Agent 1 (硬體診斷師) -> ID: ${A1_ID} (${PROV_HW})"

A2_ID=$(paseo run -q --no-wait \
  --workspace "$WKS_ID" \
  --title "⚡ Agent 2：微控制器韌體與感測師" \
  --provider "$PROV_FW" \
  "你是通用軟硬體整合團隊的【Agent 2：微控制器韌體與感測訊號工程師】（乾淨環境暖機，請勿修改檔案）。請閱讀 prompts/1-controls-3/02-agent2-esp32c3-firmware.md 備用，簡短回覆『Agent 2 乾淨環境就緒，等待總指揮派工』即可結束。")
echo "  • Agent 2 (韌體感測師) -> ID: ${A2_ID} (${PROV_FW})"

A3_ID=$(paseo run -q --no-wait \
  --workspace "$WKS_ID" \
  --title "🎭 Agent 3：電腦軟體與互動橋接師" \
  --provider "$PROV_SW" \
  "你是通用軟硬體整合團隊的【Agent 3：電腦軟體與互動媒體橋接師】（乾淨環境暖機，請勿修改檔案）。請閱讀 prompts/1-controls-3/03-agent3-stage-software-bridge.md 備用，簡短回覆『Agent 3 乾淨環境就緒，等待總指揮派工』即可結束。")
echo "  • Agent 3 (軟體橋接師) -> ID: ${A3_ID} (${PROV_SW})"

echo ""
echo "======================================================================"
echo "  👑 [Step 3/3] 建立主控總指揮 Agent（自由命題模式，不強制綁定題庫）..."
echo "======================================================================"

LEAD_ID=$(paseo run -q --no-wait \
  --workspace "$WKS_ID" \
  --title "👑 總指揮：軟硬體整合 Lead (1控3)" \
  --provider "$PROV_LEAD" \
  "你是本工作區的【👑 總指揮 Lead Integrator】，旗下已綁定 3 位待命專職子代理（當使用者提出需求後，請用 Paseo MCP send_agent_prompt 調度它們協同解決）：
- 🔌 Agent 1（硬體與電路診斷師・唯讀）: agentId = ${A1_ID}
- ⚡ Agent 2（微控制器韌體與感測師）: agentId = ${A2_ID}
- 🎭 Agent 3（電腦軟體與互動橋接師）: agentId = ${A3_ID}

請閱讀 prompts/1-controls-3/00-commander-lead.md（暫不呼叫子代理、不改檔案），接著向使用者發出簡潔的開工歡迎訊息：
1. 宣告乾淨的『1 主控 + 3 專職』多 Agents 軟硬體整合環境已就緒！
2. 請使用者直接自由描述今天想做的任何題目、自訂專題構想或想解決的軟硬體問題。
3. 補充說明：（選配參考）若沒有自訂題目，也可隨時選用教材庫內的【生理探測案例】或【ESP-NOW 雙人題庫（僅在選擇雙人 ESP-NOW 時才需選配設定 GROUP_ID）】。")
echo "  • 👑 總指揮 Lead     -> ID: ${LEAD_ID} (${PROV_LEAD})"

echo ""
echo "======================================================================"
echo "  🎉 乾淨的 1 控 3 多 Agents 環境已架設完成！"
echo "     請打開 Paseo 左側欄進入：【${WKS_TITLE}】(${WKS_ID})"
echo "     點開【👑 總指揮】即可自由輸入任何你想做的軟硬體創作題目！"
echo "======================================================================"
