import { describe, it, expect, vi, afterEach } from 'vitest';
import { Window } from 'happy-dom';

afterEach(() => {
  vi.unstubAllGlobals();
  vi.useRealTimers();
  vi.resetModules();
});

async function load() {
  vi.useFakeTimers();
  const win = new Window({ url: 'https://example.com' });
  win.document.body.innerHTML = '<input autocomplete="one-time-code" type="text">';
  const sent: unknown[] = [];
  vi.stubGlobal('window', win);
  vi.stubGlobal('document', win.document);
  vi.stubGlobal('MutationObserver', win.MutationObserver);
  vi.stubGlobal('chrome', {
    i18n: { getMessage: () => 'Fill' },
    runtime: {
      sendMessage: (message: unknown) => {
        sent.push(message);
        return Promise.resolve();
      },
    },
  });
  await import('../src/content/suggest');
  const button = win.document.querySelector('button');
  return { win, button, sent };
}

describe('suggest button', () => {
  it('is added next to a code field', async () => {
    const { button } = await load();
    expect(button).not.toBeNull();
  });

  it('ignores clicks a page script makes', async () => {
    const { button, sent } = await load();
    button!.click();
    expect(sent).toHaveLength(0);
    expect(button!.isConnected).toBe(true);
  });

  it('asks for a fill on a real user click', async () => {
    const { win, button, sent } = await load();
    const event = new win.MouseEvent('click', { bubbles: true, cancelable: true });
    Object.defineProperty(event, 'isTrusted', { value: true });
    button!.dispatchEvent(event);
    expect(sent).toEqual([{ t: 'sigilbox-suggest-fill' }]);
    expect(button!.isConnected).toBe(false);
  });
});
