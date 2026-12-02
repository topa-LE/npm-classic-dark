/*
 * NPM Classic Blue Dark
 * Shared Switcher Core
 * Version: 0.1.1
 */
(() => {
    'use strict';

    if (window.NPMClassicSwitchers) return;

    const modules = new Map();
    let scheduled = false;

    function mount() {
        const header = document.querySelector('header.navbar');

        if (!header) return;

        const native = [...header.querySelectorAll(
            'button.hide-theme-light, button.hide-theme-dark'
        )].find(el => el.getBoundingClientRect().width > 0);

        if (!native || !native.parentElement) return;

        const parent = native.parentElement;
        const rect = native.getBoundingClientRect();

        let group = document.getElementById(
            'npm-classic-switchers'
        );

        if (!group) {
            group = document.createElement('div');
            group.id = 'npm-classic-switchers';
        }

        Object.assign(parent.style, {
            alignItems: 'center',
            flexWrap: 'nowrap',
            flexShrink: '0'
        });

        parent.style.setProperty(
            'display', 'inline-flex', 'important'
        );

        Object.assign(group.style, {
            display: 'inline-flex',
            alignItems: 'center',
            flexWrap: 'nowrap',
            flexShrink: '0',
            gap: '4px',
            marginInline: '4px',
            verticalAlign: 'middle'
        });

        if (group.parentElement !== parent) {
            parent.appendChild(group);
        }

        const classes = [...native.classList]
            .filter(c => !c.startsWith('hide-theme-'))
            .join(' ');

        const entries = [...modules.values()]
            .sort((a, b) => a.order - b.order);

        for (const entry of entries) {
            let button = document.getElementById(entry.id);

            if (!button) {
                button = document.createElement('button');
                button.id = entry.id;
                button.type = 'button';
                button.title = entry.title;
                button.setAttribute('aria-label', entry.title);
                button.innerHTML = entry.content;

                button.addEventListener('click', event => {
                    entry.onClick?.(event, button);
                });

                group.appendChild(button);
            }

            if (button.className !== classes) {
                button.className = classes;
            }

            Object.assign(button.style, {
                width: rect.width + 'px',
                height: rect.height + 'px',
                minWidth: rect.width + 'px',
                boxSizing: 'border-box',
                padding: '0',
                display: 'inline-flex',
                alignItems: 'center',
                justifyContent: 'center',
                fontSize: '20px',
                fontWeight: '500',
                lineHeight: '1'
            });
        }
    }

    function mountFooter() {
        const footer = document.querySelector('footer.footer');

        if (!footer) return;

        if (footer.querySelector('#npm-classic-footer-link')) {
            return;
        }

        const original = [...footer.querySelectorAll('a[href]')]
            .find(link => /^fork me on github$/i.test(
                link.textContent.trim()
            ));

        if (!original || !original.parentElement) return;

        const group = document.createElement('span');
        group.id = 'npm-classic-footer-link';

        const link = document.createElement('a');

        link.className = original.className;
        link.href = 'https://github.com/topa-LE/npm-classic-dark';
        link.target = '_blank';
        link.rel = 'noopener noreferrer';
        link.textContent = 'My Dark NPM Themes';

        group.appendChild(link);
        group.appendChild(document.createTextNode(' · '));

        original.before(group);
    }

    function schedule() {
        if (scheduled) return;

        scheduled = true;

        requestAnimationFrame(() => {
            scheduled = false;
            mountFooter();
            mount();
        });
    }

    window.NPMClassicSwitchers = {
        register(entry) {
            modules.set(entry.id, entry);
            schedule();
        }
    };

    function start() {
        const observer = new MutationObserver(schedule);

        observer.observe(document.body, {
            childList: true,
            subtree: true
        });

        observer.observe(document.documentElement, {
            attributes: true,
            attributeFilter: ['data-bs-theme', 'data-theme']
        });

        window.addEventListener('resize', schedule);

        schedule();
    }

    if (document.readyState === 'loading') {
        document.addEventListener(
            'DOMContentLoaded', start, { once: true }
        );
    } else {
        start();
    }
})();
