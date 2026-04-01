const { chromium } = require('playwright');
const fs = require('fs');
const TARGET_URL = 'https://pis-test.hzztai.com';

const workingFile = '/Users/zouxingyu/Desktop/模板配置/胃活检结构化模板_v1.json';
const payload = JSON.parse(fs.readFileSync(workingFile, 'utf8'));
const testKey = 'testConfirm2_' + Date.now();
payload.struct.key = testKey;
payload.struct.cn = '确认测试2';

const tempFile = '/tmp/test_confirm2_import.json';
fs.writeFileSync(tempFile, JSON.stringify(payload, null, 2));

(async () => {
  const browser = await chromium.launch({ headless: false, slowMo: 100 });
  const context = await browser.newContext();
  const page = await context.newPage();

  await page.goto(TARGET_URL, { waitUntil: 'domcontentloaded', timeout: 30000 });
  await page.fill('input[placeholder="请输入您的用户名"]', 'yanshi');
  await page.fill('input[placeholder="请输入您的密码"]', 'Demo@123');
  await page.click('button:has-text("登录"), button[type="submit"]');
  await page.waitForTimeout(3000);
  console.log('✅ Logged in');

  await page.goto(`${TARGET_URL}/setting/report`, { waitUntil: 'domcontentloaded', timeout: 30000 });
  await page.waitForTimeout(2000);

  // Click the tab more safely
  const tabs = page.locator('.el-tabs__item');
  const tabCount = await tabs.count();
  console.log('Found tabs:', tabCount);
  
  if (tabCount > 5) {
    await tabs.nth(5).click();
    await page.waitForTimeout(2000);
    console.log('Clicked tab 6');
  }

  // Click 导入
  await page.locator('button:has-text("导入")').first().click();
  await page.waitForTimeout(1500);
  console.log('Clicked import button');

  // Upload file
  const fileInput = page.locator('input[type="file"]').first();
  await fileInput.setInputFiles(tempFile);
  await page.waitForTimeout(1000);

  // Click 确认 button in the dialog
  const confirmBtn = page.locator('.el-dialog__footer button:has-text("确")');
  const confirmCount = await confirmBtn.count();
  console.log('Confirm buttons found:', confirmCount);
  
  if (confirmCount > 0) {
    await confirmBtn.click();
    console.log('Clicked confirm');
    await page.waitForTimeout(3000);
  }

  // Take screenshot
  await page.screenshot({ path: '/tmp/pis-import-confirm2.png', fullPage: true });
  console.log('Screenshot saved');

  // Check if template was created
  const checkResult = await page.evaluate(async (key) => {
    const token = sessionStorage.getItem('accessToken') || '';
    const org = sessionStorage.getItem('X-ORG-CODE') || '';
    const headers = { 'Accept': 'application/json' };
    if (token) headers['Authorization'] = `Bearer ${token}`;
    if (org) headers['X-ORG-CODE'] = org;

    const res = await fetch('/api/config/struct/report/lists', { method: 'GET', headers });
    const data = await res.json();
    const found = data.data && data.data.find(t => t.key === key);
    return { total: data.data.length, found: found ? { key: found.key, cn: found.cn } : null };
  }, testKey);

  console.log('Check result:', checkResult);

  await browser.close();
  console.log('\n✅ Done');
})();
