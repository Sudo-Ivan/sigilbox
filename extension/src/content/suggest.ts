// Opt-in content script: shows a small inline button next to OTP fields so
// the user can request a fill without opening the popup. Never fills on its
// own.
import { findOtpInputs } from './fill_logic';

declare global {
  interface Window {
    __sigilboxSuggestLoaded?: boolean;
  }
}

function msg(key: string): string {
  return chrome.i18n.getMessage(key) || key;
}

function attach() {
  if (window.__sigilboxSuggestLoaded) return;
  window.__sigilboxSuggestLoaded = true;
  const seen = new WeakSet<HTMLInputElement>();
  const scan = () => {
    for (const input of findOtpInputs(document)) {
      if (seen.has(input) || !input.isConnected) continue;
      seen.add(input);
      const button = document.createElement('button');
      button.type = 'button';
      button.textContent = msg('suggestButton');
      button.setAttribute('style', [
        'position:absolute', 'z-index:2147483646', 'font:12px sans-serif',
        'padding:2px 8px', 'border-radius:4px', 'border:1px solid #7a6ff0',
        'background:#1b1d29', 'color:#e8e9f0', 'cursor:pointer',
      ].join(';'));
      const rect = input.getBoundingClientRect();
      button.style.top = `${window.scrollY + rect.bottom + 4}px`;
      button.style.insetInlineStart = `${window.scrollX + rect.left}px`;
      button.addEventListener('click', (event) => {
        event.preventDefault();
        if (!event.isTrusted) return;
        void chrome.runtime.sendMessage({ t: 'sigilbox-suggest-fill' });
        button.remove();
      });
      document.body.appendChild(button);
      setTimeout(() => button.remove(), 30000);
    }
  };
  scan();
  let scheduled = false;
  const observer = new MutationObserver(() => {
    if (scheduled) return;
    scheduled = true;
    setTimeout(() => {
      scheduled = false;
      scan();
    }, 150);
  });
  observer.observe(document.documentElement, { childList: true, subtree: true });
}

attach();

export {};
