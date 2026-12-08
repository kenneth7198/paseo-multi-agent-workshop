# 🚀 學生 10 分鐘起手式指南：一鍵自動建立 Paseo 新 Workspace ＋ 部署 4 個多 Agents 戰隊

歡迎來到 **穿戴裝置表演 × Paseo 多 Agents 實戰工作坊**！
你只需要貼上一段 **「全自動建置起手式 Prompt」**（或跑一行終端機腳本），Paseo 就會**自動幫你開一個全新的 Workspace，並在裡面一次建好 4 個分工明確的 Agents（1 個總指揮 + 3 個專職子代理）**！

---

## 步驟 0（老師開課前 1 分鐘設定 GitHub 權限）

教材庫位址：`https://github.com/kenneth7198/paseo-multi-agent-workshop`
- 至 GitHub Repo 的 **`Settings` → `General`** 勾選 **`Template repository`**，並設為 **Public**（若維持 Private 則於 `Collaborators` 加入學生帳號）。

---

## 步驟 1：確認已安裝 Paseo 與基礎環境

```bash
# 若尚未安裝 Paseo CLI：
npm install -g @getpaseo/cli
paseo onboard
```

---

## 步驟 2（核心！）：貼上這段 Prompt → 自動開新 Workspace 並一次建好 4 個 Agents！

在 Paseo 裡**隨便打開任何一個現有的對話視窗**，直接複製貼上以下這段 **【全自動建新工作區 + 部署 4 Agents 起手式咒語】**（它不會只做口頭規劃，而是會立刻動手建出新 Workspace 與全部 4 隻 Agents！）：

```text
請幫我執行【穿戴裝置表演 1 控 3 多 Agents 工作站 — 全自動建置起手式】。
請務必「立刻實際呼叫 Paseo MCP 工具建立新 Workspace 與 4 個 Agents」，絕對不要只做口頭規劃或等我回覆才建立！請嚴格依序執行以下 6 步：

1. 【準備教材目錄】：
   檢查目前目錄是否即為 `paseo-multi-agent-workshop`（含有 `wearable-esp32c3/KIT_115_1_COMPONENT_WIRING_ATLAS.md`），若不在當前目錄，請先檢查 `~/paseo-multi-agent-workshop` 是否存在；若都不存在，請執行 `git clone https://github.com/kenneth7198/paseo-multi-agent-workshop.git ~/paseo-multi-agent-workshop`，並取得該專案的絕對路徑 `<REPO_PATH>`。

2. 【自動建立一個全新的 Paseo Workspace】：
   呼叫 Paseo MCP `create_workspace`：
   - `isolation`: `"local"`
   - `path`: `"<REPO_PATH>"`
   - `title`: `"穿戴表演 1控3 Workshop (實戰組)"`
   - `background`: `false`（必須顯示在左側欄！）
   記下回傳的新工作區 ID `<NEW_WKS_ID>`。

3. 【盤點可用模型】：
   呼叫 `list_providers` 與 `list_models`，從 `status: "available"` 的供應商中挑選模型（優先混搭不同模型，例如 `antigravity` 與 `codex` 或 `claude`）。

4. 【立刻在新 Workspace 內實際建立 3 個專職子 Agents】：
   對以下三個角色分別呼叫 `create_agent`（全部必須傳入 `workspaceId: "<NEW_WKS_ID>"`、`background: false`、`notifyOnFinish: false`）：
   - **Agent 1** (`title: "🔌 Agent 1：硬體接線診斷師 (唯讀)"`)：設為唯讀（或在 `settings.systemPrompt` 嚴格規定禁止修改任何檔案），`initialPrompt` 為：「你是 Agent 1 硬體接線與電氣診斷師（嚴格唯讀不改檔）。請閱讀 prompts/1-controls-3/01-agent1-hardware-wiring.md 與 wearable-esp32c3/KIT_115_1_COMPONENT_WIRING_ATLAS.md，並執行一次 node hw-bridge/hw_doctor.js --scan 檢查 USB 連接埠，簡短回報就緒待命。」
   - **Agent 2** (`title: "⚡ Agent 2：ESP32-C3 韌體感測師"`)：`initialPrompt` 為：「你是 Agent 2 ESP32-C3 韌體與感測訊號工程師（課前暖機暫不改檔）。請閱讀 prompts/1-controls-3/02-agent2-esp32c3-firmware.md 與確認 hw-bridge/ 下三支 .ino 範本存在，簡短回報就緒待命。」
   - **Agent 3** (`title: "🎭 Agent 3：舞台 OSC 橋接師"`)：`initialPrompt` 為：「你是 Agent 3 舞台軟體與 OSC 橋接師（課前暖機暫不改檔）。請閱讀 prompts/1-controls-3/03-agent3-stage-software-bridge.md 並執行一次 npm run test:bridge 驗證 OSC :7000 雙向通路，簡短回報就緒待命。」
   記下這三隻新 Agent 的 `agentId`（`<A1_ID>`、`<A2_ID>`、`<A3_ID>`）。

5. 【自我健檢與自動修復（防 OAuth 過期紅燈）】：
   呼叫 `get_agent_status` 檢查 `<A1_ID>`、`<A2_ID>`、`<A3_ID>`（若有 `pendingPermissions` 請用 `respond_to_permission` 放行唯讀檢查；若任一隻出現 `status: "error"` 如 OAuth 過期，請立刻呼叫 `archive_agent` 封存它，並改用另一個可用的 `provider/model` 重新 `create_agent` 替換，確保無任何紅燈錯誤！）。

6. 【在新 Workspace 內建立第 4 個 Agent — 👑 總指揮 Lead（綁定前 3 隻 ID）】：
   在同一個 `workspaceId: "<NEW_WKS_ID>"` 呼叫 `create_agent`（`background: false`）：
   - `title`: `"👑 總指揮：軟硬體整合 Lead (1控3)"`
   - `initialPrompt`: 將剛剛確認健康的 `<A1_ID>`、`<A2_ID>`、`<A3_ID>` 完整寫入，要求它讀取 `prompts/1-controls-3/00-commander-lead.md`，記住旗下三位子代理 ID（未來直接用 `send_agent_prompt` 調度它們），並列出 `wearable-esp32c3/BIOSENSOR_CASES_115_1.md` 的三大生理探測案例與 `wearable-esp32c3/ESPNOW_DUET_CHALLENGES.md` 的六道 ESP-NOW 雙人題目，邀請我們這組選題與設定 `GROUP_ID` 開工！

全部建立完成後，請回報新 Workspace 名稱、ID 以及 4 個已就緒 Agents 的清單，指引我點擊 Paseo 左側欄切換過去開工！
```

---

## 替代方案：不想貼長 Prompt？終端機一行指令也能自動開新 Workspace ＋ 建好 4 個 Agents！

如果你已經在專案目錄下，也可以直接在終端機執行我們寫好的自動部署腳本：

```bash
# 1. 先跑環境與硬體序列埠健檢 (選配)
bash scripts/setup-workshop.sh

# 2. 一鍵在 Paseo 建立全新 Workspace 並自動部署好 4 個 Agents (1 總指揮 + 3 專職子代理)！
bash scripts/bootstrap-paseo-4agents.sh "穿戴表演 第1組 Workshop"
```

執行完畢後，打開 Paseo 左側欄點進 **`穿戴表演 第1組 Workshop`**，裡面 **4 個 Agents 已經全部排排站好**，直接點開 **`👑 總指揮：軟硬體整合 Lead (1控3)`** 告訴它你們要做哪一題就能開始聯調軟硬體！
