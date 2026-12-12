# 王牌狂潮 · ACE RIOT 2.1

用 LÖVE 11.5 和 Lua 制作的单人动作生存游戏。角色会自动攻击，你来控制走位和冲刺。冲进红色箭头带反击，在升级时搭配技能，击败三幕首领后还可以接着挑战无尽模式。

**[下载 Windows 免安装版](https://github.com/Siceto/AceRiot/releases/download/v2.1.0/AceRiot-v2.1.0-Win64.zip)** · [下载 .love 版](https://github.com/Siceto/AceRiot/releases/download/v2.1.0/AceRiot-v2.1.0.love) · [21 秒动作演示](https://github.com/Siceto/AceRiot/releases/download/v2.1.0/AceRiot-v2.1.0-Preview.mp4) · [更新记录](https://github.com/Siceto/AceRiot/releases) · [游戏说明](docs/PLAY.txt)

![六名角色的战斗动作](docs/heroes.gif)

## 先试试手感

Windows 64 位玩家请完整解压免安装包，打开 `AceRiot-2.1` 文件夹，双击 `AceRiot.exe`。安装了 LÖVE 11.5 的玩家也可以直接打开 .love 文件。从源码运行时，用 LÖVE 11.5 打开 `game` 文件夹。音效、音乐和字体都已随包提供。

主菜单按 **V** 进入练习场。按 **Q** 切换六个角色，试试守卫的回旋光盾、矿工的熔岩石、白兔的冰晶。站住、起跑、攻击和冲刺时，手脚、视线和身上的配饰都跟着动作变化。

按 **1 到 8** 选两个技能。再按一次同一个数字就能卸下，按 **0** 清空。练习不会计入战绩。

| 按键 | 搭配 | 观察什么 |
| --- | --- | --- |
| 6 + 2 | 藤蔓和重拳 | 藤蔓把小怪拉成一团，收紧时补上一拳。 |
| 3 + 5 | 雷云和地雷花 | 带着追兵绕个圈。花被踩炸时，闪电会在敌人之间跳跃。 |
| 4 + 8 | 回声波和卫星 | 你和卫星一起发出声波，让两圈声波扫过同一群敌人。 |
| 1 + 8 | 回旋锯和卫星 | 卫星装上锯齿，贴着敌群绕圈就能切到它们。 |

![练习场里直接搭配技能](docs/practice.png)

## 开始一局

| 操作 | 键盘 |
| --- | --- |
| 选角色、调难度、开始 | 主菜单 Q / E、Tab、Enter |
| 移动、冲刺 | WASD 或方向键、空格 |
| 主动技能、轮换接龙首牌、四条 A | E、C、F |
| 升级选牌、换一批 | 1 / 2 / 3、R |
| 查技能和符文 | 升级选牌、暂停或玩法说明中按 Tab，Q / E 翻页 |
| 暂停、全屏 | Esc、F11 |

共有 32 种强化、28 枚符文、64 组组合技和 15 种元素反应。每局能培养的强化种类有限，第一幕最多选五种，后两幕各多一个位置。升级已选的技能不占新位置。想看看某个技能升级后会有什么变化，可以随时在暂停菜单里翻手册。

![技能手册](docs/manual.png)

支持鼠标和手柄。Windows 免安装版沿用 2.0 存档。更多操作和场地玩法见[游戏说明](docs/PLAY.txt)。

![第三幕中的双面狐狸](docs/late.png)

## 元素接龙

每幕选一张接龙牌。首牌决定何时发动，后面的牌依次打在同一处。先放水球再放闪电，敌人经过水面时就会触电。从第二幕开始，按 **C** 可以轮换首牌，选牌还会决定接下来在哪个场地战斗。

![选择下一幕的接龙牌和场地](docs/chain.png)

## 源码与资源

用 `python build.py` 从 game 目录生成 .love。用 `python build.py 路径` 指定已解压的 LÖVE 11.5 Windows x64 运行库目录，额外生成 Windows 文件夹和 ZIP。构建输出位于 dist。程序运行和常规打包均无需联网，也无需重建音频。

- `battle.lua`、`pressure.lua` 处理战斗、首领阶段与敌群阵型。
- `heroes.lua` 处理六名角色的主动技能和蓄力。
- `actor.lua` 控制角色的分部动画，`casts.lua` 处理各角色普通攻击的效果和绘制。
- `wild.lua` 实现新增的八个技能和十六组联动。`dojo.lua` 提供练习场。
- `prose.lua` 更新原有技能、符文和组合技的说明，`manual.lua` 绘制手册。
- `engine.lua`、`rooms.lua` 处理接龙、元素反应、交易和互动场地。
- `sigils.lua`、`resonance.lua`、`album.lua` 处理符文、组合技、收集图鉴。
- `art.lua`、`gfx.lua`、`field.lua`、`tableau.lua` 负责绘制。主菜单、暂停和升级界面分别在 ui、draft 与 catalog 模块。
- `mixer.lua` 管理音色轮换、声部上限、立体声定位和音乐过渡。

如需从随附的 CC0 样本重建音效，请安装 Python 3.10 或更新版本、numpy、scipy、soundfile 后执行 `python foley.py`。脚本读取同目录的 ace-audio-sources.zip，重建 165 个 Ogg 音效文件。5 首配乐已在 game/sound 下。

[音频作者、许可与原始资源链接](game/foley/Audio-Credits.txt) · [LÖVE 11.5](https://github.com/love2d/love/releases/tag/11.5) · [Fusion Pixel](https://github.com/TakWolf/fusion-pixel-font) · [Jersey 10](https://github.com/google/fonts/tree/main/ofl/jersey10)

本作独立实现游戏逻辑与像素画。动效设计参考了[牌面目标状态与定时事件的处理思路](https://github.com/GladdonT/balatro-source-code)，未随包分发该游戏的代码、贴图或音频。
