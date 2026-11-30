/*
 * NPM Classic Blue Dark
 * Font Switcher
 * Version: 0.2.0
 */
(() => {
    'use strict';

    const storageKey = 'npm-classic-font';
    const fonts = [
        'NPM Original',
        'Clear Sans',
        'Cuprum',
        'Dosis',
        'Inter',
        'Maven Pro',
        'Play',
        'Roboto Condensed',
        'Saira Condensed',
        'Titillium Web',
        'Ubuntu Condensed'
    ];

    let selected = 'NPM Original';
    let menu = null;
    let anchor = null;

    try {
        const saved = localStorage.getItem(storageKey);

        if (fonts.includes(saved)) {
            selected = saved;
        }
    } catch (_) {}

    function applyFont(font) {
        if (!fonts.includes(font)) return;

        selected = font;

        let style = document.getElementById(
            'npm-classic-active-font'
        );

        if (!style) {
            style = document.createElement('style');
            style.id = 'npm-classic-active-font';
            document.head.appendChild(style);
        }

        if (font === 'NPM Original') {
            style.textContent = '';
        } else {
            style.textContent = `
                :root:root {
                    --tblr-font-sans-serif:
                        "TP7 ${font}", sans-serif;
                    --tblr-body-font-family:
                        "TP7 ${font}", sans-serif;
                }

                body,
                button,
                input,
                select,
                textarea {
                    font-family:
                        "TP7 ${font}", sans-serif;
                }
            `;
        }

        try {
            localStorage.setItem(storageKey, font);
        } catch (_) {}
    }

    function closeMenu(restoreFocus = false) {
        if (menu) {
            menu.remove();
            menu = null;
        }

        if (anchor) {
            anchor.setAttribute('aria-expanded', 'false');

            if (restoreFocus && anchor.isConnected) {
                anchor.focus();
            }
        }

        anchor = null;
    }

    function positionMenu() {
        if (!menu || !anchor) return;

        if (!anchor.isConnected) {
            closeMenu();
            return;
        }

        const rect = anchor.getBoundingClientRect();

        menu.style.left = Math.max(
            8,
            Math.min(
                rect.left,
                window.innerWidth - menu.offsetWidth - 8
            )
        ) + 'px';

        menu.style.top = rect.bottom + 2 + 'px';

        menu.style.maxHeight = Math.max(
            80,
            window.innerHeight - rect.bottom - 10
        ) + 'px';
    }

    function openMenu(event, button) {
        event.stopPropagation();

        if (menu) {
            closeMenu();
            return;
        }

        anchor = button;
        anchor.setAttribute('aria-expanded', 'true');
        anchor.setAttribute('aria-haspopup', 'true');

        menu = document.createElement('div');
        menu.id = 'npm-classic-font-menu';
        menu.className = 'dropdown-menu show';

        Object.assign(menu.style, {
            position: 'fixed',
            display: 'block',
            minWidth: '200px',
            margin: '0',
            overflowY: 'auto',
            zIndex: '1080'
        });

        for (const font of fonts) {
            const item = document.createElement('button');

            item.type = 'button';
            item.className = 'dropdown-item';

            Object.assign(item.style, {
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                gap: '16px'
            });

            const label = document.createElement('span');
            label.textContent = font;

            if (font !== 'NPM Original') {
                label.style.fontFamily =
                    `"TP7 ${font}", sans-serif`;
            }

            item.appendChild(label);

            if (font === selected) {
                const check = document.createElement('span');
                check.textContent = '✓';
                check.setAttribute('aria-hidden', 'true');
                item.appendChild(check);
                item.setAttribute('aria-current', 'true');
            }

            item.addEventListener('click', () => {
                applyFont(font);
                closeMenu(true);
            });

            menu.appendChild(item);
        }

        document.body.appendChild(menu);
        positionMenu();
    }

    document.addEventListener('click', event => {
        if (
            menu &&
            !menu.contains(event.target) &&
            !anchor?.contains(event.target)
        ) {
            closeMenu();
        }
    });

    document.addEventListener('keydown', event => {
        if (event.key === 'Escape' && menu) {
            closeMenu(true);
        }
    });

    window.addEventListener('resize', () => closeMenu());
    window.addEventListener('scroll', positionMenu, true);

    applyFont(selected);

    window.NPMClassicSwitchers.register({
        id: 'npm-classic-font-switcher',
        title: 'Font Switcher',
        order: 20,
        content: '<span aria-hidden="true">Aa</span>',
        onClick: openMenu
    });
})();
