'use strict';

const fs = require('node:fs');
const path = require('node:path');

const frontend = '/app/frontend';
const index = path.join(frontend, 'index.html');

const styles = [
    ['themes/classic-blue-dark.css', '0.1.0'],
    ['themes/anthracite-dark.css', '0.1.1'],
    ['themes/petrol-gray-dark.css', '0.1.1'],
    ['npm-theme-base.css', '0.1.3'],
    ['npm-classic-fonts.css', '0.1.0']
];

const scripts = [
    ['npm-switcher-core.js', '0.1.0'],
    ['npm-theme-switcher.js', '0.3.2'],
    ['npm-font-switcher.js', '0.2.0']
];

function requireFile(relative) {
    const filename = path.join(frontend, relative);
    const stat = fs.statSync(filename);

    if (!stat.isFile() || stat.size === 0) {
        throw new Error(`Invalid asset: ${relative}`);
    }

    console.log(`Asset OK: ${relative}`);
}

for (const [file] of [...styles, ...scripts]) {
    requireFile(file);
}

const fontCss = fs.readFileSync(
    path.join(frontend, 'npm-classic-fonts.css'),
    'utf8'
);

const fonts = new Set(
    [...fontCss.matchAll(
        /url\(["']?\/(fonts\/[^"')]+\.woff2)["']?\)/g
    )].map(match => match[1])
);

if (fonts.size !== 23) {
    throw new Error(`Unexpected font count: ${fonts.size}`);
}

for (const file of fonts) {
    requireFile(file);
}

let html = fs.readFileSync(index, 'utf8');

const headStart = '<!-- NPM Classic Dark: styles -->';
const headEnd = '<!-- NPM Classic Dark: styles end -->';
const bodyStart = '<!-- NPM Classic Dark: scripts -->';
const bodyEnd = '<!-- NPM Classic Dark: scripts end -->';

function removeBlock(source, start, end) {
    const first = source.indexOf(start);
    const last = source.indexOf(end);

    if (first === -1 && last === -1) {
        return source;
    }

    if (first === -1 || last < first) {
        throw new Error(`Invalid integration markers: ${start}`);
    }

    return source.slice(0, first) +
        source.slice(last + end.length).replace(/^\r?\n/, '');
}

html = removeBlock(html, headStart, headEnd);
html = removeBlock(html, bodyStart, bodyEnd);

for (const [file] of [...styles, ...scripts]) {
    if (html.includes(`/${file}`)) {
        throw new Error(`Existing unmanaged integration: ${file}`);
    }
}

for (const tag of ['</head>', '</body>']) {
    if (html.split(tag).length !== 2) {
        throw new Error(`Unexpected HTML structure: ${tag}`);
    }
}

const styleBlock = [
    headStart,
    ...styles.map(([file, version]) =>
        `<link rel="stylesheet" href="/${file}?v=${version}">`
    ),
    headEnd
].join('\n');

const scriptBlock = [
    bodyStart,
    ...scripts.map(([file, version]) =>
        `<script defer src="/${file}?v=${version}"></script>`
    ),
    bodyEnd
].join('\n');

html = html.replace('</head>', `${styleBlock}\n</head>`);
html = html.replace('</body>', `${scriptBlock}\n</body>`);

fs.writeFileSync(index, html, 'utf8');

console.log('Styles integrated:', styles.length);
console.log('Scripts integrated:', scripts.length);
console.log('Fonts verified:', fonts.size);
console.log('NPM Classic Dark integration successful.');
