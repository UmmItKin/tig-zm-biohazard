# TIG — CS1.6 喪屍生化危機重現計劃

> 重現當年經典 **[TiGservers.com] CS1.6 伺服系列：【#7 喪屍場】** 的 100% 還原專案。

呢個 repo 為咗重現當年喺 TiG 玩 CS1.6 喪屍場嘅回憶而生。目標係 **100% copy** 當年嘅玩法、模式、Model、音效同所有細節。TiG 當年係用繁體中文 + 香港話，所以呢份 README 都會用繁體中文（香港）寫，Codebase 本身保持英文。

> ⚠️ **重要：專案仲喺度籌備緊（still under planning）。** 大部分玩法仲未完成，詳見 [TODO.md](./TODO.md)。

---

## 點樣用（Usage）

測試環境：**AMXX 1.9.0** + **Zombie Plague 5.0（已 patch 版本）**。

1. 先安裝好 **HLDS**、**Metamod**、**AMXX** 同 **Zombie Plague 5.0 patched**。
2. 將呢個 repo clone 落嚟，然後將入面嘅 **`cstrike`** 資料夾覆蓋到你伺服器嘅 **`cstrike`** 目錄。
3. Compile 所有 `.sma` 檔，將編譯出嚟嘅 `.amxx` 放入 `cstrike/addons/amxmodx/plugins/`。
4. 開伺服器。

```shell
./hlds_run -game cstrike +map de_dust2 +maxplayers 32 -insecure
```

---

## 模式簡介（Mode Introduction）

目前設計咗兩個模式，用原版《生化危機》（Resident Evil）嘅設定去命名。

> ⚠️ 同原版 TiG 嘅分別：TiG 用嘅係 **NG MODE**（Nemesis + G 混埋一齊）。但如果你玩過 RE，就會知道 **Nemesis（追擊者）係出自 RE3，而 G-Virus（威廉）係出自 RE2**，所以呢度會分開兩個模式去還原。

- **Resident Evil 2**（G 線：威廉 / G-Monster）
- **Resident Evil 3**（N 線：Nemesis）

### Resident Evil 2

每局會揀三個人做 Leader，分別係：

- **RPD Leon Kennedy**
- **Claire Redfield**
- **Ada Wong**

#### RE2 模式設定

當 RPD Leon Kennedy 喺 Ada 身邊 1 米範圍內，Leon 嘅 ATK 會提升自己嘅 30%。呢個設定係還原原版遊戲入面「Ada 要 Leon 趕去救佢」嘅劇情。

#### Leader 設定

三個 Leader 會配備唔同嘅手槍、步槍，各自有唔同嘅數值同 Model：

**RPD Leon Kennedy：**
- USP 手槍（Matilda）
- Shotgun
- 三種特製彈藥：冰彈、火彈、光彈（Flash）

**Claire Redfield：**
- USP 手槍（SLS 60）
- Shotgun
- 三種特製彈藥：冰彈、火彈、光彈（Flash）

---

## 專案結構（Project Structure）

```
cstrike/
├── addons/amxmodx/
│   ├── configs/              # zombieplague.cfg / .ini 設定檔
│   └── scripting/           # .sma 原始碼（需自行 compile）
│       ├── WeaponDynamicLight.sma      # 開槍火光效果（自加，非 TiG）
│       ├── zp50_grenade_fire.sma       # 火彈（Dynamic Light）
│       ├── zp50_grenade_frost.sma      # 冰彈（Dynamic Light）
│       ├── zp50_item_armor.sma         # 護甲 AP 100（綠色 Screen fadeout）
│       ├── zp50_item_healthkit.sma     # 補血 HP 100 / HP 300（藍色 Screen fadeout）
│       └── zp50_item_infection_bomb.sma # 感染彈（彈屍扣甲）
├── models/
│   ├── player/              # Leader Leon / Claire、Admin、N1 玩家 Model
│   └── zombie_plague/TIG_MODEL/  # 喪屍手部 Model（v_n2、v_human_knife）
└── sound/zombie_plague/TIG_SOUND/  # TiG 專屬音效
```

> 完整功能進度（邊啲已寫、邊啲未寫）請睇 [TODO.md](./TODO.md)。

---

## 參考資料（Reference）

- 《生化危機》武器資料：https://residentevil.fandom.com/wiki/Weapons_(RE2_remake)
