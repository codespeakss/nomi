# WeatherSpeaker (macOS)

一个简单的 macOS 后台工具，每天 08:00 自动获取您当前位置的今日/明日天气并用系统语音播报（中文-婷婷）。无需外部 API Key。

- 定位：ipapi.co（基于公网 IP）
- 天气：Open-Meteo（免费）
- 播报：macOS 自带 `say` 命令（Ting-Ting）
- 定时：`launchd` LaunchAgent（用户态，登录后在后台静默运行）

## 构建

```bash
swift build -c release
```

编译好的可执行文件路径：

```
WeatherSpeaker/.build/release/WeatherSpeaker
```

## 安装为每日 08:00 定时任务

1. 编辑并复制 LaunchAgent：

   将 `LaunchAgents/com.local.WeatherSpeaker.plist` 中的 `USER_NAME` 替换为你的 macOS 用户名，然后复制到：

   ```bash
   mkdir -p ~/Library/LaunchAgents
   cp LaunchAgents/com.local.WeatherSpeaker.plist ~/Library/LaunchAgents/
   ```

2. 加载/重载 LaunchAgent：

   ```bash
   launchctl unload ~/Library/LaunchAgents/com.local.WeatherSpeaker.plist 2>/dev/null || true
   launchctl load ~/Library/LaunchAgents/com.local.WeatherSpeaker.plist
   ```

3. 立即测试一次（可选）：

   ```bash
   .build/release/WeatherSpeaker
   ```

4. 日志位置：

   - 标准输出：`~/Library/Logs/WeatherSpeaker.out.log`
   - 错误输出：`~/Library/Logs/WeatherSpeaker.err.log`

> 提示：LaunchAgent 使用 `StartCalendarInterval` 在每天 08:00 触发；`RunAtLoad` 会在你登录后立即运行一次（便于验证），之后按每天 08:00 定时运行。

## 自启动与静默

- 该工具作为 LaunchAgent 运行，随用户登录自动生效，在后台静默执行，无图形界面。
- 播报使用系统语音，如需静音时段，可改为仅写日志或通过 `say` 的 `-r/-v` 调整语速和声音。

## 自定义

- 语音：在 `Sources/WeatherSpeaker/main.swift` 中 `speak(...)` 调用里可修改为其它中文声音（如 "Mei-Jia"）。
- 语速：`rateWPM: 180` 可调整播报语速。
- 时间：修改 plist 中的 `Hour`/`Minute` 即可。

### 免打扰与启停快捷键

- 免打扰：程序内置免打扰时段，`22:00–08:00` 与 `12:00–15:00` 不播报。
- 全局启停：通过隐藏标记文件 `~/Library/Application Support/WeatherSpeaker/.disabled` 控制：
  - 若文件存在 → 关闭播报；
  - 若文件不存在 → 开启播报。

已提供快捷脚本（项目根目录 `WeatherSpeaker/` 下）：

```
enable.sh   # 开启播报（删除禁用标记）
disable.sh  # 关闭播报（创建禁用标记）
toggle.sh   # 在开启/关闭之间切换
```

首次使用请赋予可执行权限：

```bash
chmod +x WeatherSpeaker/enable.sh WeatherSpeaker/disable.sh WeatherSpeaker/toggle.sh
```

在 macOS 上绑定键盘快捷键（通过“快捷指令”App）：

1. 打开“快捷指令”App，新建快捷指令，例如命名为“切换天气播报”。
2. 添加动作“运行 Shell 脚本”，脚本填写：
   ```bash
   sh /Users/<你的用户名>/codespeakss/nomi/WeatherSpeaker/toggle.sh
   ```
   将路径中的用户名与工程路径替换为你的实际路径。
3. 点击“快捷指令”右上角“i”→“添加键盘快捷键”，设置你喜欢的组合键（例如 `Ctrl+Option+W`）。
4. 之后按下该快捷键即可在开启/关闭播报之间一键切换。

提示：你也可以把 `enable.sh` 或 `disable.sh` 分别绑定到不同快捷键，实现单独的开启/关闭。

## 卸载

```bash
launchctl unload ~/Library/LaunchAgents/com.local.WeatherSpeaker.plist
rm ~/Library/LaunchAgents/com.local.WeatherSpeaker.plist
```
