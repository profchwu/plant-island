# 小島苗圃 3D · Plant Island

使用 **Blender 5.3 + Godot 4.7.2** 製作的第三人稱 3D 植物探索教育遊戲。

對象：國小高年級。學習目標：依構造特徵分類根、莖、葉，並說出主要功能。建議課堂安排約 10–15 分鐘，尚待實際學生試玩確認。

## 遊玩與操作

- 自由探索 9 個植物調查點，順序不限；走近後分類並選擇功能。
- WASD／方向鍵移動，E 調查；滑鼠右鍵拖曳鏡頭，滾輪縮放。
- 畫面上提供移動、鏡頭及互動按鈕。小螢幕建議橫向使用。
- 每站第一次完成獲得 1 木材。回中央棚架基地，每 3 木材建造一項圍籬、花圃或小屋。
- 完成九站後，在基地進行 6 題新例子挑戰與 3 項口語自我檢核。
- 可下載學習紀錄；口語能力需由老師／同學聆聽確認。
- 進度只保存在本機瀏覽器，沒有帳號、追蹤或學生資料上傳。

## 專案與資產

開啟 `project.godot` 即可在 Godot 編輯；入口為 `main.tscn`／`main.gd`。

- `assets/*.glb`：Blender 製作的島嶼、3D 角色、建築。
- `source_art/*.blend`：可編輯的 Blender 原始檔。
- `tools/build_world.py`：可重建模型的 Blender Python 腳本。
- `tools/test_game.gd`：Godot 引擎內整合檢查。
- `docs/`：GitHub Pages 網頁匯出，單執行緒、Compatibility renderer。

角色以使用者參考圖的圓眼鏡、棕髮、米色上衣與背心為靈感，由程式在 Blender 建立原創 3D 幾何；四肢樞紐由 Godot 隨移動動畫化。模型是風格化教學示意，不是精密植物圖譜。此版包含探索、植物任務與建造，沒有完整釣魚／作物生長系統。

## 重建與匯出

```text
blender --background --python tools/build_world.py
godot --headless --editor --path . --import --quit
godot --headless --path . --script tools/test_game.gd
node tools/get-web-template.mjs
godot --headless --path . --export-release Web web/index.html
```

將 `web/` 內容複製到 `docs/`，提交至 main；GitHub Pages 選擇 main /docs。
網頁需支援 WebGL 2 與 WebAssembly。初次下載約 50 MB，載入速度視網路與裝置而定。

## 授權與來源

Noto Sans TC 字型來自 Google Fonts，依 SIL Open Font License 發布，見 `assets/FONT-LICENSE.txt`。Godot 引擎為 MIT 授權，相關聲明隨網頁匯出附帶於本專案 THIRD-PARTY.md。使用者提供的原始參考圖片不放入公開 3D 遊戲資產。

尚待學生試玩、教師內容審查與不同手機裝置效能測試。學習成效不因 AI 設計或程式通關測試而視為已驗證。

線上遊玩：https://profchwu.github.io/plant-island/

2026-12-02：28 項 Godot 整合檢查通過；已在瀏覽器確認 WebGL 場景載入與植物互動。GitHub Pages 初次部署成功。
