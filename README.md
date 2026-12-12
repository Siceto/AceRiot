# 王牌狂潮 · ACE RIOT 2.0

一款用 LÖVE 11.5 和 Lua 制作的单人动作生存游戏。自动发牌，手动走位。冲进敌方的红色箭头带反击，把不同元素接成连招。在第三幕击败黑桃国王后，可以带着这一局的牌组继续无尽挑战。

**[下载 Windows 64 位免安装版](https://github.com/Siceto/AceRiot/releases/download/v2.0.0/AceRiot-v2.0.0-Win64.zip)**　·　[下载 .love 版](https://github.com/Siceto/AceRiot/releases/download/v2.0.0/AceRiot-v2.0.0.love)　·　[更新记录](https://github.com/Siceto/AceRiot/releases)　·　[游戏说明](docs/PLAY.txt)

![实战中的金色牌桌、藏宝室与雷火连爆](docs/late.png)

## 先玩一局

Windows 玩家请完整解压 ZIP，打开 `AceRiot-2.0` 文件夹，双击 `AceRiot.exe` 即可离线游玩。已安装 LÖVE 11.5 的玩家也可以打开 `.love` 文件或源码中的 `game` 文件夹。

| 操作 | 键盘 |
| --- | --- |
| 选角色、调难度 | 主菜单 Q / E、Tab |
| 移动、冲刺 | WASD 或方向键、空格 |
| 主动技能、轮换首牌、四条 A | E、C、F |
| 选牌、换一批 | 1 / 2 / 3、R |
| 暂停、全屏 | Esc、F11 |

详见[游戏说明](docs/PLAY.txt)。支持鼠标和手柄。旧版玩家可在 Windows 免安装版继续使用原有存档。各角色最高通关难度、组合技和元素反应收集从新版开始记录。

## 2.0 有什么新玩法

六名角色各有一套主动技能和蓄力方式。每幕选一张接龙牌，首牌的条件满足时，整列依次发动。水球接闪电能让水面持续放电，闪电再接铁球就能打出电磁炮。第二幕起，选牌还会决定接下来的场地。

三幕依次开放 5、6、7 个强化位。你可以从 24 种强化和 28 枚符文中挑选搭配，探索 48 组组合技和 15 种元素反应。金色牌桌提供 10 种附带代价的交易，遇到不适合的选择也可以直接领取补给。

## 这一局想试什么

- 用白兔钟表匠带「水上漂」和「冰锥」，往追兵方向冲刺，铺成冰面后回溯脱身。
- 用黑桃风暴边走边下电桩，配合「蓄电池」和「水炮」，让宝石变成第二套供电来源。
- 用矿工带「火柴盒」「火焰瓶」「龙卷风」，把着火的敌人卷到雷阵上再按 E。
- 选「弹球室」接连撞桩刷新冲刺，或进「镜子大厅」引导红弹穿门，让追踪牌替你反击。

![选场地并预览接龙反应](docs/chain.png)

## 源码与资源

用 `python build.py` 从 game 目录生成 .love。用 `python build.py 路径` 指定已解压的 LÖVE 11.5 Windows x64 运行库目录，额外生成 Windows 文件夹和 ZIP。构建输出位于 dist。程序运行和常规打包均无需联网，也无需重建音频。

- `battle.lua`、`pressure.lua` 处理战斗、首领阶段与敌群阵型。
- `heroes.lua` 处理六名角色的主动技能、蓄力与像素立绘。
- `engine.lua`、`rooms.lua` 处理接龙、元素反应、交易和互动场地。
- `sigils.lua`、`resonance.lua`、`album.lua` 处理符文、组合技、收集图鉴。
- `art.lua`、`gfx.lua`、`field.lua`、`tableau.lua` 负责绘制。主菜单、暂停和升级界面分别在 ui、draft 与 catalog 模块。
- `mixer.lua` 管理音色轮换、声部上限、立体声定位和音乐过渡。

如需从随附的 CC0 样本重建音效，请安装 Python 3.10 或更新版本、numpy、scipy、soundfile 后执行 `python foley.py`。脚本读取同目录的 ace-audio-sources.zip，重建 165 个 Ogg 音效文件。5 首配乐已在 game/sound 下。

[音频作者、许可与原始资源链接](game/foley/Audio-Credits.txt) · [LÖVE 11.5](https://github.com/love2d/love/releases/tag/11.5) · [Fusion Pixel](https://github.com/TakWolf/fusion-pixel-font) · [Jersey 10](https://github.com/google/fonts/tree/main/ofl/jersey10)

本作独立实现游戏逻辑与像素画。动效设计参考了[牌面目标状态与定时事件的处理思路](https://github.com/GladdonT/balatro-source-code)，未随包分发该游戏的代码、贴图或音频。
