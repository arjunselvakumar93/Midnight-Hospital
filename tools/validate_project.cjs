'use strict';
const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const root = path.resolve(__dirname, '..');
const godot = process.argv[2] || process.env.GODOT || 'godot';
const entries = [
  { name: 'import', args: ['--editor', '--quit'] },
  { name: 'runtime', args: ['--quit-after', '120'] },
  { name: 'phase2', args: ['--script', 'tests/phase2_smoke.gd'], count: 55 },
  { name: 'phase3', args: ['--script', 'tests/phase3_progression.gd'], count: 74 },
  { name: 'phase4', args: ['--script', 'tests/phase4_stealth.gd'], count: 53 },
  { name: 'phase5', args: ['--script', 'tests/phase5_horror.gd'], count: 34 },
  { name: 'phase6', args: ['--script', 'tests/phase6_mvp.gd'], count: 61 },
  { name: 'phase61', args: ['--script', 'tests/phase61_performance.gd'], count: 12 },
  { name: 'phase7a', args: ['--script', 'tests/phase7a_campaign.gd'], count: 27 },
  { name: 'phase7b', args: ['--script', 'tests/phase7b_surgery.gd'], count: 24 },
  { name: 'phase7c', args: ['--script', 'tests/phase7c_morgue.gd'], count: 34 },
  { name: 'phase7d', args: ['--script', 'tests/phase7d_lab.gd'], count: 18 },
  { name: 'phase7e', args: ['--script', 'tests/phase7e_finale.gd'], count: 18 },
  { name: 'phase7f', args: ['--script', 'tests/phase7f_campaign.gd'], count: 13 },
  { name: 'v11-regression', args: ['--script', 'tests/v11_regression.gd'], count: 79 },
  { name: 'navigation-guidance', args: ['--script', 'tests/navigation_guidance.gd'], count: 36 },
];
const selected = process.env.VALIDATION_FILTER;
const runEntries = selected ? entries.filter(entry => selected.split(',').includes(entry.name)) : entries;
if (selected && runEntries.length !== selected.split(',').length) {
  console.error('VALIDATION_FILTER includes an unknown suite name');
  process.exit(2);
}
fs.mkdirSync(path.join(root, '.tools', 'validation'), { recursive: true });
const results = [];
for (const entry of runEntries) {
  const result = spawnSync(godot, ['--headless', '--path', root, ...entry.args], {
    cwd: root, encoding: 'utf8', timeout: 150000,
    env: { ...process.env, GODOT_SILENCE_ROOT_WARNING: '1' }, maxBuffer: 8 * 1024 * 1024,
  });
  const output = (result.stdout || '') + (result.stderr || '');
  fs.writeFileSync(path.join(root, '.tools', 'validation', `${entry.name}.log`), output);
  const count = (output.match(/^PASS:/gm) || []).length;
  const errors = /SCRIPT ERROR|Parse Error|FAIL:|NavigationServer navigation map query failed|ERROR: Failed (?:loading|to load)|Missing browser navigation/i.test(output);
  if (result.error || result.status !== 0 || errors || (entry.count && count !== entry.count)) {
    console.error(output);
    console.error(result.error || `${entry.name} failed: exit ${result.status}, ${count} checks`);
    process.exit(1);
  }
  results.push({ name: entry.name, checks: count, exit: result.status });
  console.log(`PASS ${entry.name}: ${count} assertions, exit 0`);
}
fs.writeFileSync(path.join(root, '.tools', 'validation', 'summary.json'), JSON.stringify(results, null, 2));
console.log('PASS total: '+results.reduce((sum,r)=>sum+r.checks,0)+' gameplay assertions plus import/runtime validation');
