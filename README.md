# ARIS Local Copilot Pipeline

让 GitHub Copilot 在本地帮你跑科研流程：找 idea、规划实验、分析结果、循环改进、整理成论文草稿。

这是一个不依赖 Claude API、OpenAI API、Codex MCP 的本地版科研工作流骨架。核心思路不是再造一个云端 agent 平台，而是把 GitHub Copilot、PowerShell、状态文件、技能封装和人工 checkpoint 串成一条可落地的研究流水线。

如果你喜欢 Auto-claude-code-research-in-sleep 的工作流设计，但不想接外部 API，或者你更想先在本地把流程跑通，这个项目就是给你的。

## 为什么值得看

- 不接外部 API：以本地 GitHub Copilot 为主，不依赖 Claude API、OpenAI API、Codex MCP。
- 工作流不是聊天记录：所有关键中间产物都落盘到 reports、experiments、paper、state。
- 适合长期研究：不是一次性 prompt，而是可反复推进、可恢复、可检查的流程骨架。
- 适合 agent 发现：已经补好项目级 skills 和 .github/copilot-instructions.md。
- 适合继续扩展：后续可以接本地模型、实验脚本、LaTeX 编译、自动图表生成。

## 这项目解决什么问题

很多人用 Copilot 做科研，卡在三个地方：

1. 对话很强，但流程断裂。今天 brainstorm，明天实验，后天写作，材料散落一地。
2. 结果很多，但无法收敛。实验结论、叙事变化、审稿意见没有统一状态。
3. 本地能做很多事，但没有一套适合 agent 调用的工作流封装。

这个仓库做的事很简单：把科研过程拆成 6 个可发现、可复用、可持续推进的本地 skill。

## 快速开始

### 方式 1：直接用 PowerShell

```powershell
# 1. 初始化本地工作区
powershell -ExecutionPolicy Bypass -File .\scripts\aris-local.ps1 init

# 2. 工作流 1：找方向、读资料、出 idea
powershell -ExecutionPolicy Bypass -File .\scripts\aris-local.ps1 idea-discovery -Topic "你的研究方向"

# 3. 中间实验闭环：先规划实验，再分析结果
powershell -ExecutionPolicy Bypass -File .\scripts\aris-local.ps1 experiment-runner -Topic "你的课题" -ExperimentName "pilot-a"
powershell -ExecutionPolicy Bypass -File .\scripts\aris-local.ps1 result-analysis -Topic "你的课题" -ResultPath "experiments/results"

# 4. 工作流 2：review -> fix -> rerun
powershell -ExecutionPolicy Bypass -File .\scripts\aris-local.ps1 auto-review-loop -Topic "你的课题"
powershell -ExecutionPolicy Bypass -File .\scripts\aris-local.ps1 auto-review-loop -Topic "你的课题" -AdvanceRound -LastScore 6.5

# 5. 工作流 3：从 narrative 到论文草稿
powershell -ExecutionPolicy Bypass -File .\scripts\aris-local.ps1 paper-writing

# 6. 全流程准备
powershell -ExecutionPolicy Bypass -File .\scripts\aris-local.ps1 research-pipeline -Topic "你的研究方向"
```

### 方式 2：直接用 VS Code Agent Skills

本项目已经内置项目级 skills，适合在 Copilot Chat 里按工作流触发：

- /idea-discovery
- /experiment-runner
- /result-analysis
- /auto-review-loop
- /paper-writing
- /research-pipeline

## 功能亮点

- 6 个本地可组合 skills：从方向探索到论文草稿，可以单独用，也可以串起来。
- 三段式主流程：找 idea、做 review loop、写论文，中间补了实验执行准备与结果分析闭环。
- 显式状态持久化：pipeline-state.json、REVIEW_STATE.json、ROUND_XX.md、RESULT_ANALYSIS.md 全部落地。
- 适配 GitHub Copilot：通过 prompt bundle 让 Copilot 输出稳定落到固定文件，而不是漂在聊天窗口里。
- 适配 agent 使用：通过 .github/copilot-instructions.md 优先路由到本地 skills。
- 透明可审计：每一步输入、输出、决策文件都在仓库内，方便回看和复盘。

## 它和原版 ARIS 的关系

这个项目受 Auto-claude-code-research-in-sleep 启发，但定位不同。

原版 ARIS 的核心优势，是执行模型和独立审稿模型分开，靠跨模型对抗审查提高质量。这个本地版不尝试伪装成同等级替代品，而是明确聚焦在以下目标：

- 用本地 GitHub Copilot 跑通同样的流程骨架。
- 用状态文件和技能封装把流程稳定下来。
- 把科研工作流从零散聊天升级为可持续维护的工程结构。

换句话说，它更像是 ARIS 的本地化、轻量化、可扩展底座。

## 工作流

这套 workflow 可以单独使用，也可以串联：

- 探索新方向：从工作流 1 开始，用 /idea-discovery。
- 已有想法和初步实现：直接进入实验闭环和 /auto-review-loop。
- 已经有 narrative：直接进入 /paper-writing。
- 想把整条链先铺好：直接用 /research-pipeline。

### 完整流程

```text
/idea-discovery -> /experiment-runner -> 执行实验 -> /result-analysis -> /auto-review-loop -> /paper-writing
	找方向/出idea         规划实验           跑代码/收结果        分析结论            循环改进             论文草稿
```

### 工作流 1：文献调研与找 Idea

适用场景：

- 只有一个宽泛方向，还没有具体题目。
- 手头有 papers 和 notes，但还没整理成结构化判断。
- 想要一份可以继续推进的 IDEA_REPORT.md，而不是一次性 brainstorm。

流程会引导 Copilot 做这些事：

1. 读取 papers 和 notes 中的本地材料。
2. 先写 notes/LITERATURE_SUMMARY.md。
3. 再生成 reports/IDEA_REPORT.md。
4. 对候选 idea 做 novelty risk、feasibility、compute cost、expected signal 排序。
5. 给出适合进入 pilot 的 top ideas。

核心产物：

- notes/LITERATURE_SUMMARY.md
- reports/IDEA_REPORT.md

### 中间闭环：实验准备与结果分析

这是很多 AI 科研工作流最容易断掉的一段，本项目把它拆成两个 supporting skills。

#### 1. experiment-runner

适用场景：

- review 说需要补实验，但没明确怎么补。
- 你想把一个模糊的实验建议变成可执行 runbook。

它会生成：

- experiments/EXPERIMENT_PLAN.md
- experiments/runs/<name>/RUNBOOK.md
- experiments/runs/<name>/STATUS.json

重点不是替你跑实验，而是先把这个实验到底要回答什么问题、用什么指标、什么结果算成功写清楚。

#### 2. result-analysis

适用场景：

- 实验跑完了，但你不想让结论继续停留在终端输出里。
- 你需要把结果变成 narrative 决策和下一轮 review 的输入。

它会生成：

- reports/analysis/RESULT_ANALYSIS.md

必要时还会推动更新：

- reports/NARRATIVE_REPORT.md

### 工作流 2：自动科研循环

这不是完全自动审稿，而是本地版 review -> fix -> rerun 框架。

它适合：

- 你已经有初步结果，想系统找弱点。
- 你希望每一轮修改都有分数、问题分级和 action items。
- 你不想每次都从头回忆上一轮到底改了什么。

流程重点：

1. 生成当前轮的 review prompt bundle。
2. 更新 reports/review/ROUND_XX.md。
3. 维护 state/REVIEW_STATE.json。
4. 记录当前分数、缺陷分类、最低修复集、是否需要新实验。
5. 当达到阈值或轮数上限时自动停止。

核心安全机制：

- MAX_ROUNDS 默认 4，防止无限循环。
- REVIEW_STATE.json 持久化轮次，方便恢复。
- 明确要求不隐藏弱点，不靠改写措辞骗高分。

### 工作流 3：论文写作流水线

适用场景：

- 你已经有一版 narrative，想快速形成 paper plan 和 LaTeX 草稿。
- 你想让 Copilot 的写作更受约束，而不是自由发挥。

当前本地版会准备：

- reports/PAPER_PLAN.md
- paper/figures-plan.md
- paper/main.tex

基本原则：

- reports/NARRATIVE_REPORT.md 是唯一事实源。
- 每个重要 claim 都要有证据映射。
- 不伪造 citation、不虚构结果、不隐藏 limitation。

## 全部 Skills

| Skill | 作用 | 适合什么时候用 |
|------|------|----------------|
| idea-discovery | 本地文献调研、idea 生成、候选排序 | 还没确定具体题目时 |
| experiment-runner | 把实验建议变成可执行 runbook | 需要明确下一组实验时 |
| result-analysis | 把实验结果转成判断与叙事更新 | 跑完实验、需要下结论时 |
| auto-review-loop | 按轮次打分、找缺陷、推进修复 | 想系统迭代研究质量时 |
| paper-writing | 从 narrative 生成大纲和论文草稿 | 准备写论文时 |
| research-pipeline | 一次性准备整条工作流 | 想把全流程先铺起来时 |

## 当前目录结构

```text
.
|- .github/
|  |- copilot-instructions.md
|  |- skills/
|- experiments/
|  |- runs/
|  |- results/
|- notes/
|- paper/
|- papers/
|- prompts/
|- reports/
|  |- analysis/
|  |- copilot/
|  |- review/
|- scripts/
|- state/
|- templates/
```

## 项目怎么使用最顺

推荐这个顺序：

1. 把论文、笔记、草稿材料放进 papers 和 notes。
2. 跑 /idea-discovery，先把方向、空白和候选 idea 收敛出来。
3. 跑 /experiment-runner，把下一组实验定义清楚。
4. 实际执行实验，把输出放进 experiments/results。
5. 跑 /result-analysis，把原始输出变成可决策报告。
6. 跑 /auto-review-loop，把问题、分数、下一轮行动项固定下来。
7. 跑 /paper-writing，把已经稳定的叙事转成论文草稿。

## 适合谁

- 想用 GitHub Copilot 做科研，但不想依赖外部 API 的人。
- 喜欢 agent workflow，但更相信本地文件和显式状态的人。
- 想把科研过程工程化，而不是把所有步骤留在聊天记录里的人。
- 想在自己的研究仓库里逐步搭一条 AI 辅助流水线的人。

## 当前完成度

已完成：

- 本地 PowerShell 总入口
- 6 个项目级 skills
- prompt bundles
- state 持久化
- review round 管理
- experiment-runner 和 result-analysis 中间闭环
- research-pipeline 一键准备全流程

还没完成，但很适合继续加：

- 实验命令自动执行与日志归档
- 常见 metrics 文件自动解析
- 更完整的 LaTeX 模板与编译脚本
- 图表自动生成
- 本地模型双 reviewer 版本

## 为什么这个项目适合引流

因为它击中的不是再做一个 AI 工具，而是一个很实际的痛点：

很多人已经在用 Copilot 做科研，但缺的是一套能长期复用、能被 agent 调用、能沉淀研究状态的本地流程。

这个仓库给出的不是炫技 demo，而是一条清晰路线：

- 从想法到报告
- 从实验到结论
- 从 review 到修复
- 从 narrative 到论文草稿

如果你也在折腾本地 AI 科研工作流，欢迎基于这个仓库继续扩展。Star、Fork、提 Issue、直接拿去改都可以。

## 相关文件

- 主入口脚本：scripts/aris-local.ps1
- Agent 路由说明：.github/copilot-instructions.md
- Skills 目录：.github/skills/

## 许可

当前仓库尚未单独补充 license 文件。若你准备公开传播，建议尽快补齐许可证声明。
