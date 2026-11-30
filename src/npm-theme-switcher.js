/*
 * NPM Classic Dark
 * Theme Switcher
 * Version: 0.3.2
 */
(() => {
    'use strict';

    const storageKey = 'npm-classic-theme';

    const themes = [
        {
            id: 'original',
            name: 'NPM Original',
            background: '#171717',
            surface: '#262626',
            available: true
        },
        {
            id: 'classic-blue-dark',
            name: 'Classic Blue Dark',
            background: '#111827',
            surface: '#1f2937',
            available: true
        },
        {
            id: 'anthracite-dark',
            name: 'Anthracite Dark',
            background: '#151b23',
            surface: '#22272e',
            available: true
        },
        {
            id: 'petrol-gray-dark',
            name: 'Petrol Gray Dark',
            background: '#121a1d',
            surface: '#202a2e',
            available: true
        }
    ];

    let selected = 'classic-blue-dark';
    let menu = null;
    let anchor = null;

    try {
        let saved = localStorage.getItem(storageKey);

        // Preserve the selection from earlier releases.
        const migration = {
            'classic-blue': 'classic-blue-dark',
            'anthracite': 'anthracite-dark',
            'petrol-gray': 'petrol-gray-dark'
        };

        saved = migration[saved] || saved;

        if (themes.some(t => t.id === saved && t.available)) {
            selected = saved;
        }
    } catch (_) {}

    function applyTheme(id) {
        const theme = themes.find(t => t.id === id);

        if (!theme || !theme.available) return;

        selected = id;

        const root = document.documentElement;

        root.removeAttribute('data-npm-classic-theme');

        if (id === 'original') {
            root.removeAttribute('data-npm-theme');
        } else {
            root.setAttribute('data-npm-theme', id);
        }

        try {
            localStorage.setItem(storageKey, id);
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

    function createPreview(theme) {
        const preview = document.createElement('span');

        preview.setAttribute('aria-hidden', 'true');

        preview.innerHTML = `
            <svg xmlns="http://www.w3.org/2000/svg"
                 width="24" height="24"
                 viewBox="0 0 24 24">
                <rect x="1" y="1"
                      width="22" height="22" rx="4"
                      fill="${theme.background}"
                      stroke="#65717c"/>
                <rect x="5" y="6"
                      width="14" height="12" rx="2"
                      fill="${theme.surface}"
                      stroke="#65717c"
                      stroke-width=".5"/>
            </svg>
        `;

        Object.assign(preview.style, {
            display: 'inline-flex',
            alignItems: 'center',
            flexShrink: '0'
        });

        return preview;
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
        menu.id = 'npm-classic-theme-menu';
        menu.className = 'dropdown-menu show';

        Object.assign(menu.style, {
            position: 'fixed',
            display: 'block',
            minWidth: '200px',
            margin: '0',
            overflowY: 'auto',
            zIndex: '1080'
        });

        for (const theme of themes) {
            const item = document.createElement('button');

            item.type = 'button';
            item.className = 'dropdown-item';

            Object.assign(item.style, {
                display: 'flex',
                alignItems: 'center',
                gap: '10px'
            });

            item.appendChild(createPreview(theme));

            const label = document.createElement('span');
            label.textContent = theme.name;
            label.style.flex = '1';

            item.appendChild(label);

            if (theme.id === selected) {
                const check = document.createElement('span');

                check.textContent = '✓';
                check.setAttribute('aria-hidden', 'true');
                item.setAttribute('aria-current', 'true');

                item.appendChild(check);
            }

            if (!theme.available) {
                item.disabled = true;
                item.title = 'Coming soon';
                item.setAttribute('aria-disabled', 'true');
            }

            item.addEventListener('click', () => {
                applyTheme(theme.id);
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
    }, true);

    document.addEventListener('keydown', event => {
        if (event.key === 'Escape' && menu) {
            closeMenu(true);
        }
    });

    window.addEventListener('resize', () => closeMenu());
    window.addEventListener('scroll', positionMenu, true);

    applyTheme(selected);

    window.NPMClassicSwitchers.register({
        id: 'npm-classic-theme-switcher',
        title: 'Theme Switcher',
        order: 10,
        content: `
            <svg xmlns="http://www.w3.org/2000/svg"
                 width="24" height="24"
                 viewBox="0 0 24 24"
                 aria-hidden="true">
                <circle cx="12" cy="12" r="10"
                        fill="#d6dde3"/>
                <circle cx="7.5" cy="8" r="3"
                        fill="#e95c62"/>
                <circle cx="15.5" cy="7.5" r="3"
                        fill="#f4b73f"/>
                <circle cx="7.5" cy="15.5" r="3"
                        fill="#3bb18b"/>
                <circle cx="15.5" cy="16" r="3"
                        fill="#4d79d3"/>
            </svg>
        `,
        onClick: openMenu
    });
})();
