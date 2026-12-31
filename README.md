# 雾松关

全中文 3D 塔防游戏。率领骑士岚守住雾松峡谷，在寒鸦修道院拦下两路敌军，最后分兵保卫熔火王庭的南北两门。

**[下载 Windows 64 位游戏](https://github.com/songyinb666-prog/wusong-pass/releases/download/v0.8.0/Wusong-Pass-v0.8.0-Windows-x64.zip)**　·　[领主战实机视频](https://github.com/songyinb666-prog/wusong-pass/releases/download/v0.8.0/Wusong-Pass-v0.8.0-Gameplay.mp4)　·　[操作手册](操作与测试.md)　·　[全部截图](实机截图/)

![雾松关主菜单](实机截图/主菜单.png)

## 开始游戏

下载上方的 Windows 压缩包，完整解压，双击「雾松关.exe」。将同名的 .pck 文件留在旁边。需要支持 Vulkan 的显卡，无需安装 Godot。GitHub 自动生成的 Source code 压缩包供开发使用。

首次游玩可从「战役地图」进入「雾松峡谷」。点击金色地基建塔，右键道路调动骑士，按空格暂停。Esc 打开菜单，Tab 选择地图，F 隐藏界面，F11 切换全屏。

## 第八版 · v0.8.0

- 三张战役地图各有十二波，另有无尽挑战、星级与本机最高纪录。
- 四类建筑有八条进阶分支。第 3、6、9 波后选择祝福，搭配盾墙和烽火援军。
- 七类敌军包含飞行石翼兽、治疗祭司与灰烬领主。领主半血召唤两名祭司，先击败祭司可以提前破盾。
- 战役和无尽分别按地图自动保存。交战中退出会回到本波准备期。

| 战役地图 | 第十二波 |
| --- | --- |
| ![战役地图](实机截图/战役地图.png) | ![第十二波](实机截图/第12波.png) |
| ![冰霜布阵](实机截图/冰霜布阵.png) | ![灰烬领主](实机截图/灰烬领主.png) |

## 运行源码

使用 Godot 4.5.1 导入 [工程/project.godot](工程/project.godot)，按 F5 运行。游戏入口是 game.tscn，main.tscn 用于直接测试战场。切换到工程目录后可以运行以下检查。

```sh
godot --headless --import
godot --headless --script war_test.gd
godot --headless --script campaign_test.gd
```

[验收报告](验收报告.md) · [逐波测试数据](逐波实测.csv) · [资产与许可](资产与许可.md)

引擎、字体和第三方材质遵循各自的许可证。仓库未为原创代码和素材另行指定开源许可证。
