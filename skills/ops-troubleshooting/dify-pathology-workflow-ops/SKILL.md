---
name: dify-pathology-workflow-ops
description: This skill should be used when the user asks to "导入 Dify 工作流", "在 Dify 里测试工作流", "调 Dify 模型", "切换 provider 或模型", "批测镜下所见工作流", "审查 Dify 输出", "发布新的镜下所见版本", or needs end-to-end operations for the pathology Dify workflow including YAML import, provider/model tuning, direct Dify UI smoke tests, offline Excel batch tests, severe-error audits, and report generation.
---

# Dify Pathology Workflow Ops

把病理“镜下所见”Dify 工作流的常见操作压成固定流程，让小模型也能稳定执行：**导入 / 发布 / 调参 / 实机抽测 / 批测 / 严重错误审查 / 报告落盘**。

## When to use
- 用户要把新的 `.yml` 导入 Dify 或发布新版本
- 用户要求“不要离线脚本，直接在 Dify 里测试”
- 用户要切换 provider / 模型 / 并发策略
- 用户要拿 `.xlsx` 导出数据做批测、补跑、合并、审查
- 用户要判断“能不能接生产”或要逐行排查严重错误

## Default workspace assumptions
- 优先工作目录：`/Users/zouxingyu/Desktop/dify设计`
- 默认 Dify 地址：`http://127.0.0.1`
- 当前稳定工作流通常位于：`玄同医枢-镜下所见-DeepSeek官方版-v*.yml`
- 报告默认输出到同一工作目录，格式固定为：`.xlsx + .json + .md`

## Core rules
- **用户明确要求 Dify 实机时，不要用离线批测代替。** 必须进入 Dify 编排页，用真实“测试运行”。
- **用户要求覆盖率/全量统计时，优先使用工作区已有批测脚本。**
- **免疫组化 / 原位杂交 / 倾向 / 不能除外 / 建议进一步检查** 属于高风险项；生产判断必须严格审查是否被错误输出。
- **任何“可上线”结论都要保守。** 至少检查：`error=0`、严重错误为 0、没有明确张冠李戴。
- **每次操作后都要落文件。** 不只口头汇报。

## Workflow decision tree

### 1) 导入 / 发布 / 页面调试
优先使用 Playwright 直接操作 Dify 页面。

执行顺序：
1. 打开 `http://127.0.0.1`
2. 进入目标 app 的 `编排` 页面
3. 如需导入：使用导入入口上传 `.yml`
4. 如需发布：确认页面显示目标版本，再点击 `发布`
5. 刷新确认状态为 `已发布`

详细做法见：`references/direct-dify-ui.md`

### 2) Dify 实机抽测（用户说“不用脚本，直接在 Dify 调用”）
优先在编排页右上角点 **测试运行**，用 Playwright 做真实 UI 调用。

固定动作：
1. 打开目标 app 的 `workflow` 页面
2. 点击 `测试运行`
3. 切到 `输入`
4. 填 `病理报告`
5. 点击 `开始运行`
6. 等待 `/workflows/draft/run` 返回 SSE
7. 解析 `workflow_run_id`、`status`、`outputs.text`
8. 记录到本地结果表

**小模型不要手写复杂解析逻辑。** 直接复用 `references/direct-dify-ui.md` 里的 Playwright 片段。

### 3) 离线批测 / 多 provider 批测
用户给出导出 Excel、要看命中率/空输出/错误数时，优先检查工作区已有脚本，例如：
- `offline_equivalent_batch_test_multi_provider.py`
- 其他 `batch_test_*.py` / `offline_equivalent_*.py`

执行前先确认：
- 输入列是哪一列
- 要不要去重
- 是单 provider 还是多 provider
- 错误是否后续要单独补跑

详细做法见：`references/batch-and-audit.md`

### 4) 严重错误审查 / 生产就绪判断
当用户说“逐行审查”“能不能接生产”“有没有严重错误”“有没有张冠李戴”时，优先按以下顺序：
1. 先从结果文件中抽出全量行
2. 标记高风险触发词：
   - `免疫组化`
   - `原位杂交`
   - `EBER`
   - `倾向`
   - `不能除外`
   - `建议进一步检查`
3. 审查这些行是否仍有输出
4. 再查是否有明确张冠李戴
5. 最后找覆盖缺口和冗余输出

**不要把“空输出”直接判成严重错误。**
严重错误以“本应留空却错误生成”与“明确张冠李戴”为主。

详细做法见：`references/batch-and-audit.md`

## Recommended execution patterns

### A. 导入并发布新版本
1. 找到目标 YAML
2. 用 Playwright 导入 Dify
3. 发布
4. 记录：YAML 路径、app id、是否已发布

### B. 做 10/30 例 Dify 实机抽测
1. 先建案例清单
2. 用 Playwright 逐条在 Dify 编排页跑
3. 每条保存：
   - `case_id`
   - `input_text`
   - `output_text`
   - `workflow_run_id`
   - `status`
   - `error`
   - `passed`
   - `note`
4. 用 `scripts/build_dify_test_report.py` 生成 `.xlsx/.json/.md`

### C. 跑全量批测
1. 先确认脚本和输入文件
2. 跑全量
3. 若 `error > 0`，优先抽出 error 子集单独补跑
4. 合并回主结果
5. 再做严重错误/张冠李戴审查

### D. 给生产结论
只有当以下条件同时满足时，才能给出保守正面结论：
- 全量结果 `error = 0`
- 严重错误为 0
- 明确张冠李戴为 0
- 已知关键阻塞点已验证通过

即使如此，也优先表述为：
- **“适合作为生产辅助、有人审核的流程”**
- 不轻易表述为“完全无人审核自动发报告也安全”

## File output rules
- 报告一律同时写：`.xlsx`、`.json`、`.md`
- 推荐前缀：
  - `镜下所见-vXX-Dify实机抽测-30例`
  - `结果清单（单一项目）_YYYYMMDD_HHMM-vXX全量批测`
  - `...-严重错误逐行审查`
- 同一轮测试尽量把：
  - 主结果
  - 补跑结果
  - 合并修正结果
  - 终审结果
  放在统一命名前缀下

## Additional resources
- `references/direct-dify-ui.md`：Dify 编排页实机测试、导入、发布、SSE 解析片段
- `references/batch-and-audit.md`：离线批测、补跑、合并、严重错误审查清单
- `scripts/build_dify_test_report.py`：把整理好的 case JSON 生成 `.xlsx/.json/.md`
