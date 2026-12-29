import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import vm from 'node:vm';

// Personal sources and generated plaintext stay in the ignored local directory.
const root = new URL('./.local-finance/', import.meta.url);
const read = name => readFileSync(new URL(name, root), 'utf8');
const values = JSON.parse(read('deployment-state.json'));
const context = { window: {} };
vm.createContext(context);
for (const name of ['snapshot.js', 'calculator.js']) vm.runInContext(read(name), context);
context.window.BB13Calculator.calculate(values);

let html = read('plan.html');
html = html.replace(/<link rel="stylesheet" href="style\.css[^\"]*">/, () => `<style>${read('style.css')}</style>`);
const scripts = [];
html = html.replace(/<script src="(snapshot|calculator|plan)\.js[^\"]*" defer><\/script>/g, (_, name) => {
  if (name === 'plan') scripts.push(`window.BB13DeploymentDefaults=${JSON.stringify(values)};`);
  scripts.push(read(`${name}.js`));
  return '';
});
html = html.replace('</body>', () => `<script>${scripts.join('\n').replace(/<\/script/gi, '<\\/script')}</script></body>`);
html = html.replace('개인 자금계획 · 로컬 전용', '개인 자금계획 · 비밀번호 보호');
html = html.replace('공개 배포하지 않은 로컬 계산 페이지입니다.', '비밀번호로 보호되는 개인 자금계획입니다. 입력값은 현재 브라우저에 저장됩니다.');
html = html.replace('</footer>', '<p><a href="previous.html">이전 시뮬레이션 보기</a></p></footer>');
if (/<script[^>]+src=|<link[^>]+href="style\.css/.test(html)) throw new Error('Unbundled assets remain');
mkdirSync(new URL('build/', root), { recursive: true });
writeFileSync(new URL('build/index.html', root), html);
console.log('Prepared self-contained private source.');
