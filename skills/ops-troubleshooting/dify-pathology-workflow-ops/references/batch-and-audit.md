# Batch testing and audit checklist

## Batch testing

### Before running
确认四件事：
1. 输入 Excel 的哪一列是诊断文本
2. 是否按唯一输入去重
3. 需要哪些 provider
4. `error` 是否要单独补跑

### Recommended sequence
1. 跑主批测
2. 记录：总条数 / 去重条数 / hit / empty / error
3. 若 `error > 0`：
   - 抽 error 子集
   - 单 provider 稳定补跑
   - 合并回主结果
4. 再做审查

## Severe-error review
“严重错误”优先看：
- 高风险项本应留空却仍输出
- 明确张冠李戴

### High-risk trigger words
- `免疫组化`
- `原位杂交`
- `EBER`
- `倾向`
- `不能除外`
- `建议进一步检查`

### Review output labels
至少分成：
- `severe_risk_leak`
- `cross_assignment`
- `coverage_gap`
- `redundant_output`
- `non_severe_difference`

## Production-readiness wording
更稳妥的表达：
- “适合作为生产辅助、有人审核的流程”
- “不建议作为完全无人审核自动发报告流程”

## Report schema
结果表建议字段：
- `case_id` / `row_no`
- `input_text`
- `output_text`
- `workflow_run_id`
- `status`
- `error`
- `passed`
- `result_type`
- `verification_method`
- `note`
