# Direct Dify UI operations

只在用户明确要求“直接在 Dify 里操作 / 不要离线脚本”时使用本页。

## Target page
优先进入：
- `http://127.0.0.1/app/<app-id>/workflow`

## Import / publish checklist
1. 确认当前 app 页面正确
2. 导入目标 `.yml`
3. 检查模型节点是否切到目标 provider / model
4. 点击 `发布`
5. 刷新并确认页面显示 `已发布`

## Test-run checklist
每条用例都执行：
1. 点击 `测试运行`
2. 点击 `输入`
3. 填入 `病理报告`
4. 点击 `开始运行`
5. 等待 `/workflows/draft/run` 的 POST 响应
6. 解析 SSE，取：
   - `workflow_started.workflow_run_id`
   - `workflow_finished.data.status`
   - `workflow_finished.data.outputs.text`
   - `workflow_finished.data.error`

## Proven Playwright snippet
```js
async function parseSSE(text) {
  const chunks = text.split(/\n\n+/).map(s => s.trim()).filter(Boolean)
  const events = []
  for (const chunk of chunks) {
    const dataLines = chunk
      .split('\n')
      .filter(line => line.startsWith('data: '))
      .map(line => line.slice(6))
    if (!dataLines.length) continue
    try { events.push(JSON.parse(dataLines.join('\n'))) } catch {}
  }
  return events
}

async function runCase(page, inputText) {
  await page.getByText('输入').first().click()
  await page.getByRole('textbox', { name: '病理报告' }).fill(inputText)
  const respPromise = page.waitForResponse(
    r => r.url().includes('/workflows/draft/run') && r.request().method() === 'POST',
    { timeout: 120000 }
  )
  await page.getByRole('button', { name: '开始运行' }).click()
  const resp = await respPromise
  const sse = await resp.text()
  const events = await parseSSE(sse)
  const started = events.find(e => e.event === 'workflow_started')
  const finished = [...events].reverse().find(e => e.event === 'workflow_finished')
  return {
    workflow_run_id: started?.workflow_run_id || finished?.workflow_run_id || null,
    status: finished?.data?.status || null,
    output_text: finished?.data?.outputs?.text ?? '',
    error: finished?.data?.error || ''
  }
}
```

## Operational hints
- 大于 5 条的批次，优先拆成 3–5 条一组，避免 tool timeout
- 如果首条出现 provider 超时，优先重跑该条，不要直接判 workflow 逻辑失败
- 测试结果页一般比日志页更可靠；保留 `workflow_run_id` 即可回查
