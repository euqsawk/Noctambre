// Ouvre la version web dans Chrome, lance une partie et refuse la publication si une erreur sort.
import http from 'node:http'; import fs from 'node:fs'; import path from 'node:path'; import puppeteer from 'puppeteer-core';
const dire = (...m) => { const t = m.join(' ') + '\n'; let i = 0; const b = Buffer.from(t); while (i < b.length) { try { i += fs.writeSync(1, b, i); } catch (e) { if (e.code !== 'EAGAIN') throw e; } } }; // ecriture immediate, rien ne se perd a la sortie
process.exitCode = 1; // un essai interrompu compte comme un echec
const racine = process.argv[2]; const types = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png' };
const serveur = http.createServer((q, r) => { const f = path.join(racine, decodeURI(q.url.split('?')[0]) === '/' ? 'index.html' : decodeURI(q.url.split('?')[0])); if (!f.startsWith(racine) || !fs.existsSync(f)) { r.writeHead(404).end(); return; } r.writeHead(200, { 'Content-Type': types[path.extname(f)] || 'application/octet-stream' }); fs.createReadStream(f).pipe(r); }).listen(8123);
const nav = await puppeteer.launch({ executablePath: process.env.CHROME || '/usr/bin/google-chrome', headless: true, args: ['--no-sandbox', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--autoplay-policy=no-user-gesture-required'] });
const page = await nav.newPage(); await page.setViewport({ width: 390, height: 844, deviceScaleFactor: 1, isMobile: true, hasTouch: true }); const erreurs = []; let mesures = 0;
page.on('console', m => { const t = m.text(); if (t.startsWith('MESURE')) mesures++; dire('[console]', t.slice(0, 400)); if (/SCRIPT ERROR|SHADER ERROR|Shader compilation|ERROR:/i.test(t) && !/leaked|still in use/.test(t)) erreurs.push(t); });
page.on('pageerror', e => { dire('[page]', e.message); erreurs.push(e.message); });
const pause = ms => new Promise(r => setTimeout(r, ms)); const image = async nom => { const b = await page.screenshot({ type: 'jpeg', quality: 55 }); fs.writeFileSync(`essai_${nom}.jpg`, b); if (process.env.IMAGES) dire(`[image ${nom}]` + b.toString('base64')); };
const t0 = Date.now(); await page.goto('http://localhost:8123/', { waitUntil: 'load' }); let pret = false;
while (Date.now() - t0 < 120000) { if (!(await page.$('#status'))) { pret = true; break; } await pause(500); }
dire('demarrage', pret, Date.now() - t0, 'ms', 'message', pret ? '' : await page.$eval('#mot', e => e.textContent)); await pause(9000); await image('menu');
await page.touchscreen.tap(195, 622); await pause(9000); await image('arbre'); await page.touchscreen.tap(195, 206); await pause(4000); await image('sort'); await page.touchscreen.tap(195, 206); await pause(9000); await image('jeu'); await page.touchscreen.touchStart(195, 600); await page.touchscreen.touchMove(260, 560); await pause(9000); await image('marche'); await page.touchscreen.touchEnd();
await page.goto('http://localhost:8123/?mesure', { waitUntil: 'load' }); const t1 = Date.now(); while (!mesures && Date.now() - t1 < 90000) await pause(500); await image('foule');
await nav.close(); serveur.close(); dire('erreurs', erreurs.length, 'mesures', mesures); await pause(3000); if (!pret || !mesures || erreurs.length) { console.error(erreurs.slice(0, 5).join('\n')); process.exit(1); } process.exit(0);
