# 王牌狂潮 · ACE RIOT

一款用 LÖVE 11.5 和 Lua 制作的单人动作生存游戏。飞牌自动追击敌人，你负责走位、冲刺和选牌。每幕坚持 60 秒再挑战首领，连过三幕后可以继续无尽模式。

**[下载 Windows 64 位免安装版](https://github.com/Siceto/AceRiot/releases/download/v1.2.0/AceRiot-v1.2.0-Win64.zip)** · [版本记录](https://github.com/Siceto/AceRiot/releases) · [完整操作说明](docs/PLAY.txt)

下载后完整解压，打开 `AceRiot` 文件夹，双击 `AceRiot.exe`。请保留同目录下的 DLL 文件。游戏支持离线游玩，筹码、永久强化和设置保存在本机。

![实战截图](docs/late.png)

## 第一局怎么玩

按 Enter 用红心戏法师开局。绕着敌群移动，拾取绿色宝石，每次升级从三张牌中选一张。连续击破 20 个敌人能触发狂潮。累计击破 60 个敌人后，按 F 打出四条 A，清除弹幕并吸取宝石。

| 操作 | 键盘 | 鼠标 |
| --- | --- | --- |
| 移动 | WASD 或方向键 | 按住左键 |
| 冲刺 | 空格或左 Shift | 右键 |
| 四条 A | F | 中键或点击下方技能条 |
| 升级选牌 | 1、2、3 | 点击卡牌 |
| 换牌 | R | 点击换牌按钮 |
| 暂停 | Esc 或 P | 点击右上角暂停按钮 |

主菜单按 Q / E 更换起始牌组，按 Tab 切换难度。游戏中按 F11 切换全屏。画面含闪光和震动，可在设置中关闭震动和显像管滤镜。

## 试试这些组合

三套起始牌组、16 种强化、16 种符文，共有 24 组组合技。选牌时，金色提示会标出即将激活的组合。

- **回旋飞牌 + 飞牌分裂**　回程时分裂的碎片会追踪敌人。
- **小型黑洞 + 陨石雨**　黑洞把敌人聚在一起，再追加一颗巨型陨石。
- **冲刺分身 + 火焰拖尾**　起点、终点各留下一个分身，追击的敌人还会穿过火焰。

![组合技图鉴](docs/recipes.png)

## 1.2 音效增强版

36 类事件使用 108 个音效样本。纸牌、筹码、骰子按动作轮换声音，普通命中、暴击和清场各有独立反馈。受伤、首领预警和大招期间，配乐会短暂降低。支持沿用 1.1 的本地存档与音量设置。

## 从源码运行

安装 [LÖVE 11.5](https://github.com/love2d/love/releases/tag/11.5)，在仓库根目录运行以下命令，或将 `game` 文件夹拖到 LÖVE 程序上。

```sh
love game
```

游戏运行所需的字体、配乐和音效均已包含在 `game/`。重建音频才需要 Python。参见[构建与素材说明](docs/BUILD.txt)。

## 素材与许可

- [LÖVE 运行库许可](docs/LOVE.txt)
- [Fusion Pixel](game/fonts/OFL.txt) 与[所用字体许可](game/fonts/LICENSES/)、[Jersey 10](game/fonts/OFL-Jersey.txt)
- Kenney 的 [Casino Audio](https://kenney.nl/assets/casino-audio) 和 [Impact Sounds](https://kenney.nl/assets/impact-sounds) 使用 CC0 1.0，两份许可随附于 [game/foley](game/foley/)。音效经过剪裁、调音和分层混合。

本项目独立实现游戏逻辑和视觉资源，未包含参考游戏的代码或美术文件。
