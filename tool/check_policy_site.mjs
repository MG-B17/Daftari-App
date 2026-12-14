import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const SITE_DIR = path.resolve(__dirname, '../privacy-policy');
const ALLOWED_CANONICAL_ORIGINS = new Set([
  'https://daftari-privacy.vercel.app/',
  'https://daftari-privacy.vercel.app/delete-account',
]);

function readFile(relPath) {
  const full = path.join(SITE_DIR, relPath);
  assert.ok(fs.existsSync(full), `Missing required site file: ${relPath}`);
  return fs.readFileSync(full, 'utf8');
}

function resolveRouteOrFile(ref) {
  if (ref === '/' || ref === '/index.html') {
    return path.join(SITE_DIR, 'index.html');
  }
  const clean = ref.replace(/^\/+/, '').split('?')[0].split('#')[0];
  const direct = path.join(SITE_DIR, clean);
  if (fs.existsSync(direct) && fs.statSync(direct).isFile()) {
    return direct;
  }
  const asHtml = path.join(SITE_DIR, `${clean}.html`);
  if (fs.existsSync(asHtml) && fs.statSync(asHtml).isFile()) {
    return asHtml;
  }
  return null;
}

function extractAttrs(html, attrName) {
  const regex = new RegExp(`\\b${attrName}="([^"]*)"`, 'g');
  const results = [];
  let match;
  while ((match = regex.exec(html)) !== null) {
    results.push(match[1]);
  }
  return results;
}

function run() {
  // 1. Verify required files & vercel.json config.
  const vercelJson = JSON.parse(readFile('vercel.json'));
  assert.equal(vercelJson.cleanUrls, true, 'vercel.json must set cleanUrls: true');
  assert.equal(
    vercelJson.trailingSlash,
    false,
    'vercel.json must set trailingSlash: false',
  );
  readFile('styles.css');
  const siteJsSource = readFile('site.js');

  const require = createRequire(import.meta.url);
  const { I18N, normalizeLang } = require(path.join(SITE_DIR, 'site.js'));
  assert.ok(I18N && I18N.ar && I18N.en, 'site.js must export I18N.ar and I18N.en');

  const enKeys = Object.keys(I18N.en).sort();
  const arKeys = Object.keys(I18N.ar).sort();
  assert.deepEqual(arKeys, enKeys, 'I18N.ar and I18N.en must have identical key sets');
  for (const key of enKeys) {
    assert.ok(
      typeof I18N.en[key] === 'string' && I18N.en[key].trim().length > 0,
      `Empty EN translation for ${key}`,
    );
    assert.ok(
      typeof I18N.ar[key] === 'string' && I18N.ar[key].trim().length > 0,
      `Empty AR translation for ${key}`,
    );
  }

  // Verify language normalization helper.
  assert.equal(normalizeLang('ar'), 'ar');
  assert.equal(normalizeLang('ar-EG'), 'ar');
  assert.equal(normalizeLang('en-US'), 'en');
  assert.equal(normalizeLang('fr'), null);

  // Verify site.js updates html lang and dir dynamically.
  assert.match(siteJsSource, /document\.documentElement\.lang\s*=\s*resolved/);
  assert.match(
    siteJsSource,
    /document\.documentElement\.dir\s*=\s*resolved === 'ar' \? 'rtl' : 'ltr'/,
  );

  const pages = [
    {
      file: 'index.html',
      expectedCanonical: 'https://daftari-privacy.vercel.app/',
      expectedDataPage: 'policy',
    },
    {
      file: 'delete-account.html',
      expectedCanonical: 'https://daftari-privacy.vercel.app/delete-account',
      expectedDataPage: 'delete',
    },
  ];

  for (const page of pages) {
    const html = readFile(page.file);

    // Exactly one <h1>.
    const h1Matches = html.match(/<h1\b[^>]*>/gi) ?? [];
    assert.equal(
      h1Matches.length,
      1,
      `${page.file} must have exactly one <h1>, found ${h1Matches.length}`,
    );

    // Valid <html lang="..." dir="..."> and <title> and <meta name="description">.
    assert.match(
      html,
      /<html\s+lang="(en|ar)"\s+dir="(ltr|rtl)"\s*>/,
      `${page.file} must declare valid lang and dir on <html>`,
    );
    assert.match(html, /<title>[^<]+<\/title>/, `${page.file} must have a <title>`);
    assert.match(
      html,
      /<meta\s+name="description"\s+content="[^"]+"\s*\/>/s,
      `${page.file} must have a meta description`,
    );
    assert.ok(
      html.includes(`<link rel="canonical" href="${page.expectedCanonical}" />`),
      `${page.file} missing canonical link ${page.expectedCanonical}`,
    );
    assert.ok(
      html.includes(`<body data-page="${page.expectedDataPage}">`),
      `${page.file} missing body data-page="${page.expectedDataPage}"`,
    );

    // No leftover #delete-account anchor or tab/section-toggling classes.
    assert.equal(
      html.includes('#delete-account'),
      false,
      `${page.file} must not contain #delete-account anchor`,
    );
    assert.equal(
      html.includes('id="delete-account"'),
      false,
      `${page.file} must not contain id="delete-account"`,
    );
    assert.equal(
      html.includes('lang-section'),
      false,
      `${page.file} must not use mixed lang-section toggling`,
    );

    // Verify every href & src: no external http(s) resources except allowed canonical links.
    const refs = [...extractAttrs(html, 'href'), ...extractAttrs(html, 'src')];
    for (const ref of refs) {
      if (ref.startsWith('mailto:')) continue;
      if (/^https?:\/\//i.test(ref)) {
        assert.ok(
          ALLOWED_CANONICAL_ORIGINS.has(ref),
          `${page.file} references disallowed external URL: ${ref}`,
        );
        continue;
      }
      assert.ok(
        resolveRouteOrFile(ref) !== null,
        `${page.file} has unresolved internal reference: ${ref}`,
      );
    }

    // Every data-i18n, data-mailto-subject-key, and data-copied-key exists in AR & EN.
    const i18nKeys = [
      ...extractAttrs(html, 'data-i18n'),
      ...extractAttrs(html, 'data-mailto-subject-key'),
      ...extractAttrs(html, 'data-copied-key'),
    ];
    assert.ok(i18nKeys.length > 0, `${page.file} must declare data-i18n keys`);
    for (const key of i18nKeys) {
      assert.ok(
        Object.prototype.hasOwnProperty.call(I18N.en, key),
        `${page.file} references missing EN key: ${key}`,
      );
      assert.ok(
        Object.prototype.hasOwnProperty.call(I18N.ar, key),
        `${page.file} references missing AR key: ${key}`,
      );
    }
  }

  // Verify both pages include a matching "Last updated" line and a
  // not-for-children statement in both EN and AR.
  for (const [prefix, file] of [
    ['policy', 'index.html'],
    ['delete', 'delete-account.html'],
  ]) {
    const html = readFile(file);
    const updatedKey = `${prefix}.hero.meta.updated`;
    const childrenKey = `${prefix}.children.body`;

    assert.ok(
      html.includes(`data-i18n="${updatedKey}"`),
      `${file} must render ${updatedKey}`,
    );
    assert.ok(
      html.includes(`data-i18n="${childrenKey}"`),
      `${file} must render ${childrenKey}`,
    );

    assert.match(
      I18N.en[updatedKey] ?? '',
      /^Last updated:\s+\S+/,
      `${file} EN missing Last updated date (${updatedKey})`,
    );
    assert.match(
      I18N.ar[updatedKey] ?? '',
      /^آخر تحديث:\s+\S+/,
      `${file} AR missing Last updated date (${updatedKey})`,
    );

    assert.match(
      I18N.en[childrenKey] ?? '',
      /not directed to children/i,
      `${file} EN missing not-for-children statement (${childrenKey})`,
    );
    assert.match(
      I18N.ar[childrenKey] ?? '',
      /غير موجّه إلى الأطفال/,
      `${file} AR missing not-for-children statement (${childrenKey})`,
    );
  }
  assert.equal(
    I18N.en['policy.hero.meta.updated'],
    I18N.en['delete.hero.meta.updated'],
    'EN Last updated date must match across index.html and delete-account.html',
  );
  assert.equal(
    I18N.ar['policy.hero.meta.updated'],
    I18N.ar['delete.hero.meta.updated'],
    'AR Last updated date must match across index.html and delete-account.html',
  );

  // Deletion page required Play disclosures in both EN and AR.
  const deleteHtml = readFile('delete-account.html');
  const deleteEnText = Object.entries(I18N.en)
    .filter(([k]) => k.startsWith('delete.'))
    .map(([, v]) => v)
    .join('\n');
  const deleteArText = Object.entries(I18N.ar)
    .filter(([k]) => k.startsWith('delete.'))
    .map(([, v]) => v)
    .join('\n');

  assert.ok(deleteHtml.includes('teamdaftari@gmail.com'), 'Deletion page missing support email');
  assert.ok(deleteEnText.includes('Daftari'), 'Deletion EN copy missing app name');
  assert.ok(deleteArText.includes('دفتري'), 'Deletion AR copy missing app name');
  assert.ok(
    deleteEnText.includes('Settings → Account → Delete account'),
    'Deletion EN copy missing in-app path',
  );
  assert.ok(
    deleteArText.includes('الإعدادات ← الحساب ← حذف الحساب'),
    'Deletion AR copy missing in-app path',
  );
  assert.ok(
    deleteEnText.includes('7 calendar days'),
    'Deletion EN copy missing processing timeframe',
  );
  assert.ok(
    deleteArText.includes('7 أيام تقويمية'),
    'Deletion AR copy missing processing timeframe',
  );
  assert.ok(deleteEnText.includes('24 hours'), 'Deletion EN copy missing 24h receipt note');
  assert.ok(deleteArText.includes('24 ساعة'), 'Deletion AR copy missing 24h receipt note');

  console.log(
    `POLICY_SITE_CHECKS_PASSED (${pages.length} pages, ${enKeys.length} bilingual keys verified)`,
  );
}

run();
