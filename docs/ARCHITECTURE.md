# Mio Galgame Architecture

本项目基于 Godot 4.8（1440×900，`Light Sky Terrace` 浅色系、严格 0px 直角设计规范）。
所有剧情台词、选项、背景、立绘、指针动作与反馈分支均由 `res://data/ep00_story.json` 单一真源驱动。

> **导出提醒**：使用 Godot 导出可执行文件时，请在 `export_presets.cfg` 的 `include_filter` 中包含 `*.json`，确保剧本数据随包导出。

## 目录分层

```text
data/
  ep00_story.json                # 剧情单一真源（台词、选项、背景、立绘、cursor_action、fail_branches、pass_feedback）
scenes/
  01_Title_Screen.tscn           # 标题页
  02_Main_Stage_Normal.tscn      # 主舞台（立绘 + 代码终端 + 对话框 + 指针覆盖层）
  04_CI_Progress_Tree.tscn       # EP00 横向 CI DAG 进度树
scripts/
  core/
    ep00_script_parser.gd        # JSON 剧本解析器与变量插值（EP00ScriptParser）
    ep00_dag_data.gd             # CI 进度树纯拓扑与布局定义（EP00DagData）
    mio_runner.gd                # 本机 `/opt/homebrew/bin/mio run` 真实编译器调用（MioRunner）
    code_evaluator.gd            # 编译器调度、本地预览回退、call_you/call_mio 与报错分支判定（CodeEvaluator）
    save_manager.gd              # 本地存档读写 user://mio_save.json（SaveManager）
  ui/
    theme/
      light_sky_theme.gd         # Light Sky Terrace 配色常量、SystemFont、0px StyleBox 与扁平按钮样式（LightSkyTheme）
    stage/
      stage_visuals.gd           # 背景缓存、white_fade 转场、立绘缓存与 center/left/right/hide 缓动（StageVisuals）
      cursor_choreographer.gd    # Q 版小手指针裁剪、手打代码演示、快进补全与关键字框选（CursorChoreographer）
      dialogue_presenter.gd      # 逐字打字机、停顿延迟、自动播放、回看历史与选项覆盖层（DialoguePresenter）
    title_screen.gd              # 标题页控制器
    main_stage_normal.gd         # 主舞台胶水控制器（节点绑定、信号连接、章节推进）
    ci_progress_tree.gd          # CI 进度树控制器
    corner_brackets.gd           # 四角取景框装饰
    orbital_rings.gd             # 标题页轨道环装饰
    sparkle_stars.gd             # 星芒粒子装饰
    shimmer_line.gdshader        # 高光扫线着色器
    sunlight_rays.gdshader       # 阳光射线着色器
```

## `ep00_story.json` 核心字段

- `portraits` / `backgrounds`：逻辑名到 `res://assets/...` 路径的映射表。
- `nodes[]`：章节节点数组，每个节点包含：
  - `id` / `title` / `next`：节点标识、标题与通关后跳转的下一节点。
  - `code_file` / `initial_code`：代码终端页签文件名与初始代码。
  - `steps[]`：剧情步骤列表，支持 `speaker`、`expression` / `portrait`、`bg`、`transition`、`transition_sec`、`slot`（`center`/`left`/`right`/`hide`）、`scale`、`delay_sec`、`ui`、`cursor_action`（`type_and_select` / `select_keyword`）及 `type: "choice"` 选项步骤。
  - `fail_branches`：错误/吐槽分支（如 `default_call_you`、`tamper_call_mio_literal`、`tamper_call_mio_followup`、`reassign_teisu`、`c_keyword`、`missing_semicolon`）。
  - `pass_feedback`：运行通过后依次播放的反馈步骤，播完点击进入 `next`。

## 新增章节接入方式

1. 在 `res://data/ep00_story.json` 的 `nodes[]` 中新增节点，填写 `id`、`title`、`code_file`、`initial_code`、`steps`、`fail_branches`、`pass_feedback` 和 `next`。
2. 如需在 `04_CI_Progress_Tree.tscn` 中展示新节点，在 `scripts/core/ep00_dag_data.gd` 的 `GROUPS` / `NODES` / `EDGES` 中添加拓扑坐标与连线。
3. 无需在 UI 脚本中硬编码台词或代码；若新章节需要特殊编译器校验，可统一扩展 `scripts/core/code_evaluator.gd`。
