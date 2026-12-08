# 🚀 學生與創作者起手式指南：建立乾淨的「1 控 3」多 Agents 軟硬體整合環境

歡迎來到 **Paseo × ESP32-C3 軟硬體整合多 Agents 工作坊**！
本起手式的設計原則是：**先把「乾淨的多 Agents 協作環境（1 個主控 + 3 個專職子代理）」架設好**，不綁死任何特定題目——環境就緒後，你可以**自由告訴主控 Agent 任何你自己想做的創作題目**（教材內的生理探測或 ESP-NOW 雙人題庫皆為可選配參考，不強制選題或填寫 `GROUP_ID`）。

---

## 步驟 0（老師開課前 1 分鐘設定 GitHub 權限）

教材庫位址：`https://github.com/kenneth7198/paseo-multi-agent-workshop`
- 至 GitHub Repo 的 **`Settings` → `General`** 勾選 **`Template repository`**，並設為 **Public**（若維持 Private 則於 `Collaborators` 加入學生帳號）。

---

## 步驟 1：貼上這段起手式 Prompt（可自選是否開全新乾淨 Workspace，先建好 4 個待命 Agents！）

在 Paseo 任一對話視窗貼上以下 Prompt。
- **它會先讓你選擇**要不要建立一個「全新的乾淨隔離 Workspace ＋ 4 個 Agents」（預設推薦，不污染主分支，每個專題乾乾淨淨）；
- **一旦確認，它會立刻建好乾淨環境與 4 個待命 Agents**，讓你可以直接對 **`👑 主控總指揮`** 下達任何你想做的自訂題目！

```text
請協助我執行【軟硬體整合 1 控 3 多 Agents 乾淨工作環境 — 起手式建置】。

### 第一階段：請先向我確認環境建置方式（只問這 1 題，等我選好立即動手建置！）
請先詢問我想要哪一種環境配置（若我直接回覆「1」、「好」或「預設」，即採用選項 1）：
- 【選項 1（預設推薦）】：建立一個「全新且乾淨隔離的 Paseo Workspace（獨立 Git Worktree 分支）」＋ 自動建好 4 個待命 Agents（1 主控 + 3 專職）
- 【選項 2】：建立一個「全新的 Local Paseo Workspace（共用主目錄）」＋ 自動建好 4 個待命 Agents
- 【選項 3】：不另開新 Workspace，直接在「目前所在的 Workspace」內建好 4 個待命 Agents
- 【選項 4】：暫不建立多 Agents，僅在目前對話做單一 Agent 諮詢

---

### 第二階段：當我選定選項 1 / 2 / 3 後，請「立刻實際呼叫 Paseo MCP 工具」完成以下建置（不要強制我先選題目或填 GROUP_ID 才建 Agents！）：

1. 【確認範本專案路徑】：
   檢查目前目錄或 `~/paseo-multi-agent-workshop` 是否存在教材庫；若不存在，請執行：
   `git clone https://github.com/kenneth7198/paseo-multi-agent-workshop.git ~/paseo-multi-agent-workshop`
   取得專案絕對路徑 `<REPO_PATH>`。

2. 【依我選的選項準備 Workspace】：
   - 若選【選項 1（全新乾淨隔離 Workspace）】：呼叫 `create_workspace`（`isolation: "worktree"`, `mode: "branch-off"`, `path: "<REPO_PATH>"`, `branchName: "studio/clean-project-<4碼隨機碼>"`, `title: "乾淨軟硬體整合 Studio (1控3)"`, `background: false`），記下 `<TARGET_WKS_ID>`。
   - 若選【選項 2（全新共用目錄 Workspace）】：呼叫 `create_workspace`（`isolation: "local"`, `path: "<REPO_PATH>"`, `title: "軟硬體整合 Workshop (1控3)"`, `background: false`），記下 `<TARGET_WKS_ID>`。
   - 若選【選項 3】：呼叫 `list_workspaces` 取得目前工作區的 `<TARGET_WKS_ID>`。

3. 【盤點可用健康模型】：
   呼叫 `list_providers` 與 `list_models`，從 `status: "available"` 的供應商挑選模型（優先跨模型混搭，例如 `antigravity` 與 `codex`）。

4. 【在 `<TARGET_WKS_ID>` 內立即建立 3 位通用專職子 Agents】（全部設 `workspaceId: "<TARGET_WKS_ID>"`, `background: false`, `notifyOnFinish: false`）：
   - **Agent 1** (`title: "🔌 Agent 1：硬體與電路診斷師 (唯讀)"`)：於 `settings.systemPrompt` 限定唯讀不改檔；`initialPrompt`：「你是通用軟硬體整合團隊的 Agent 1 硬體與電路診斷師（嚴格唯讀不改檔）。請閱讀 prompts/1-controls-3/01-agent1-hardware-wiring.md 與 wearable-esp32c3/KIT_115_1_COMPONENT_WIRING_ATLAS.md 備用，並執行一次 node hw-bridge/hw_doctor.js --scan 檢查目前有無連接 USB 開發板，簡短回報『Agent 1 乾淨環境就緒，等待總指揮派工』。」
   - **Agent 2** (`title: "⚡ Agent 2：微控制器韌體與感測師"`)：`initialPrompt`：「你是通用軟硬體整合團隊的 Agent 2 韌體與感測訊號工程師（目前為乾淨環境暖機，請勿修改檔案）。請閱讀 prompts/1-controls-3/02-agent2-esp32c3-firmware.md 備用，簡短回報『Agent 2 乾淨環境就緒，等待總指揮派工』。」
   - **Agent 3** (`title: "🎭 Agent 3：電腦軟體與互動橋接師"`)：`initialPrompt`：「你是通用軟硬體整合團隊的 Agent 3 電腦軟體與互動媒體（Web / OSC / TouchDesigner / Max/MSP）橋接師（目前為乾淨環境暖機，請勿修改檔案）。請閱讀 prompts/1-controls-3/03-agent3-stage-software-bridge.md 備用，簡短回報『Agent 3 乾淨環境就緒，等待總指揮派工』。」
   記下三隻子代理的 ID：`<A1_ID>`、`<A2_ID>`、`<A3_ID>`。

5. 【自我健檢防紅燈】：
   呼叫 `get_agent_status` 檢查 `<A1_ID>`、`<A2_ID>`、`<A3_ID>`（若有唯讀權限詢問請用 `respond_to_permission` 放行；若某供應商因 OAuth 過期出現 `status: "error"`，自動用 `archive_agent` 封存並換另一個可用模型補建）。

6. 【建立第 4 個主控 Agent — `👑 總指揮：軟硬體整合 Lead (1控3)`（開放自由命題！）】：
   在同一個 `workspaceId: "<TARGET_WKS_ID>"` 呼叫 `create_agent`（`background: false`）：
   - `title`: `"👑 總指揮：軟硬體整合 Lead (1控3)"`
   - `initialPrompt`:
     「你是本工作區的【👑 總指揮 Lead Integrator】，旗下已綁定 3 位待命專職子代理（當使用者提出需求後，請用 Paseo MCP `send_agent_prompt` 調度它們協同解決）：
     - 🔌 Agent 1（硬體與電路診斷師・唯讀）: `<A1_ID>`
     - ⚡ Agent 2（微控制器韌體與感測師）: `<A2_ID>`
     - 🎭 Agent 3（電腦軟體與互動橋接師）: `<A3_ID>`

     請先閱讀 `prompts/1-controls-3/00-commander-lead.md`（暫不呼叫子代理、不改檔案），接著向使用者發出簡潔的開工歡迎訊息：
     1. 宣告乾淨的『1 主控 + 3 專職』多 Agents 軟硬體整合環境已就緒！
     2. **請使用者直接自由描述今天想做的任何題目、專題構想或想解決的軟硬體問題**（單板感測、燈光馬達控制、網頁/聲音互動皆可，完全不限於特定題庫）。
     3. 補充說明：（可選配）若沒有自訂題目、想從教材範例挑選靈感，也可隨時選做【單人生理探測案例】或【ESP-NOW 雙人題庫（僅在選擇雙人 ESP-NOW 題目時才需選配設定 `GROUP_ID`）】。」

完成後，請告訴我新建好的 Workspace 名稱與 4 個 Agents 狀態，引導我點進去直接對【👑 總指揮】下達我想做的題目！
```

---

## 替代方案：終端機互動式一鍵部署腳本（同樣支援自選是否開乾淨 Workspace！）

在專案目錄下執行：

```bash
npm run setup:paseo
```

腳本會互動詢問你：
1. 是否要建立**全新的乾淨隔離 Workspace（Git Worktree）**、**全新 Local Workspace** 或**指定現有 Workspace**？
2. 確認後 **3 秒內自動建好乾淨環境與 4 個待命 Agents**，完全不強制綁定 ESP-NOW 或 `GROUP_ID`，打開 Paseo 就能直接給 **`👑 總指揮`** 你想做的題目！
