# 極光光影 Aurora Shaders

# Seed2.1lite做的光影，爲了測試奶黃包的性能

一套為 **Sodium + Iris Shaders** 新版 Minecraft 設計的自訂 GLSL 光影包，延遲渲染管線，
兼顧畫質與效能。純用戶端光影，伺服器不需要安裝。

# 沒見過光影需要在伺服器安裝

## 內建功能

- 延遲光照：太陽／月光方向光、天空間接光、方塊光源（火把／熔岩／螢石）、洞穴與夜晚環境光保底
- 陰影貼圖：PCF 柔邊陰影、陰影扭曲分配解析度、透明物體著色陰影
- 體積雲：FBM 程序雲層，前向累積透射，晝夜／雷雨變化
- 螢幕空間反射（SSR）：水面、玻璃／冰、潮濕地面鏡面反射，菲涅爾衰減
- 雨天積水：潮濕地面生成不規則水窪，粗糙度下降並增強反射
- 水下能見度：低濃度清水霧、對比提升，不再是濃厚藍霧
- 夜晚提亮：環境光保底，場景不會一片漆黑
- 大氣距離霧、雷雨壓暗、ACES 電影級色調映射、飽和／對比微調、暗角、抖動去色帶
- 地獄（下界）與末地自動停用雲層／反射／方向陰影，沿用原版霧色，避免渲染錯誤

## 安裝

1. 確認已安裝對應版本的 **Sodium** 與 **Iris Shaders**。
2. 將 `AuroraShaders.zip` 放入 `.minecraft/shaderpacks/`（不用解壓）。
3. 遊戲內「選項 → 視訊設定 → 光影包」選擇 Aurora Shaders 並套用。

## 微調

所有品質與色彩參數都集中在 `shaders/lib/config.glsl`，皆為編譯期常數，
修改後在光影介面重新載入即可。常用項目：

| 常數 | 用途 |
|---|---|
| `SHADOW_RESOLUTION` | 陰影貼圖解析度（效能／品質） |
| `SSR_MAX_STEPS` | 反射光線追蹤步數 |
| `CLOUD_SAMPLES` | 雲層光線追蹤取樣數 |
| `CLOUD_COVERAGE` | 雲量多寡 |
| `EXPOSURE / SATURATION / CONTRAST` | 曝光、飽和度、對比 |
| `NIGHT_AMBIENT_FLOOR` | 夜晚最低亮度 |
| `WATER_FOG_DENSITY` | 水下霧濃度（越低越清楚） |

## 管線流程

```
Shadow 貼圖 → Gbuffers（阿貝多／光照貼圖／法線／材質）
  → composite1 延遲光照 + 陰影 + 高光
  → composite2 體積雲 + SSR 反射 + 雨天積水
  → composite3 大氣霧 + 水下能見度 + 夜晚提亮
  → final ACES 色調映射 + 伽馬 + 暗角 + 抖動
```

## 相容性

- 測試目標：Iris （新版）+ Sodium，Minecraft Java 1.20+ 系列
- 不依賴 OptiFine 專有功能；未使用計算著色器，相容 macOS / OpenGL 3.3 環境
