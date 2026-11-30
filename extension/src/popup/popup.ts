function msg(key: string): string {
  return chrome.i18n.getMessage(key) || key;
}

function send(message: object): Promise<any> {
  return chrome.runtime.sendMessage(message);
}

document.documentElement.dir = /^(ar|he|fa|ur)/.test(chrome.i18n.getUILanguage()) ? 'rtl' : 'ltr';
const dot = document.getElementById('dot')!;
const statusEl = document.getElementById('status')!;
const hostEl = document.getElementById('host')!;
const listEl = document.getElementById('accounts')!;
const emptyEl = document.getElementById('empty')!;
const linkBox = document.getElementById('linkbox')!;
const linkBtn = document.getElementById('link') as HTMLButtonElement;
const linkNote = document.getElementById('linknote')!;
const hintEl = document.getElementById('hint')!;
const optionsBtn = document.getElementById('options') as HTMLButtonElement;

function deniedText(reason?: string): string {
  const key = `denied${(reason ?? 'rejected')[0]!.toUpperCase()}${(reason ?? 'rejected').slice(1)}`;
  return msg(key);
}

async function maybeLocked(): Promise<boolean> {
  const state = await send({ t: 'passcode-status' });
  const box = document.getElementById('unlockbox')!;
  if (!state.protected || state.unlocked) {
    box.hidden = true;
    return false;
  }
  box.hidden = false;
  document.getElementById('unlocklabel')!.textContent = msg('passcodeUnlockLabel');
  (document.getElementById('unlock') as HTMLButtonElement).textContent = msg('passcodeUnlock');
  const note = document.getElementById('unlocknote')!;
  if (state.lockedOut) note.textContent = msg('passcodeLockedOut');
  (document.getElementById('unlock') as HTMLButtonElement).onclick = async () => {
    const passcode = (document.getElementById('unlockpw') as HTMLInputElement).value;
    const result = await send({ t: 'passcode-unlock', passcode });
    if (result?.ok) {
      note.textContent = '';
      void render();
    } else {
      note.textContent = msg(result?.error === 'lockedOut' ? 'passcodeLockedOut' : 'passcodeWrong');
    }
  };
  return true;
}

async function render() {
  if (await maybeLocked()) return;
  optionsBtn.textContent = msg('settings');
  const state = await send({ t: 'get-status' });
  const status: string = state.status ?? 'disconnected';
  dot.className = `dot ${status === 'ready' ? 'ready' : status === 'locked' ? 'locked' : 'disconnected'}`;
  statusEl.textContent = msg(`status${status[0]!.toUpperCase()}${status.slice(1)}`);
  if (status === 'unpaired') {
    hintEl.hidden = false;
    hintEl.textContent = msg('pairFirst');
    return;
  }
  const found = await send({ t: 'find' });
  if (found?.error) {
    hintEl.hidden = false;
    hintEl.textContent = found.error === 'denied' ? deniedText(found.reason) : msg(`error${found.error[0].toUpperCase()}${found.error.slice(1)}`) !== `error${found.error[0].toUpperCase()}${found.error.slice(1)}` ? msg(`error${found.error[0].toUpperCase()}${found.error.slice(1)}`) : msg('errorConnect');
    return;
  }
  if (!found) return;
  hostEl.textContent = found.origin ?? '';
  const items: any[] = found.items ?? [];
  listEl.textContent = '';
  if (items.length === 0) {
    emptyEl.hidden = false;
    emptyEl.textContent = msg('noAccounts');
  } else {
    emptyEl.hidden = true;
  }
  for (const item of items) {
    const li = document.createElement('li');
    const who = document.createElement('span');
    who.className = 'who';
    who.textContent = item.name;
    const issuer = document.createElement('span');
    issuer.className = 'issuer';
    issuer.textContent = item.issuer;
    const row = document.createElement('div');
    row.className = 'row';
    const fillBtn = document.createElement('button');
    fillBtn.textContent = msg('fill');
    fillBtn.addEventListener('click', async () => {
      fillBtn.disabled = true;
      const result = await send({ t: 'fill', accountId: item.id });
      fillBtn.disabled = false;
      if (result?.error) {
        hintEl.hidden = false;
        hintEl.textContent = result.error === 'denied' ? deniedText(result.reason) : msg('fillFailed');
      } else if (result && !result.filled) {
        hintEl.hidden = false;
        hintEl.textContent = msg('noField');
      }
    });
    const copyBtn = document.createElement('button');
    copyBtn.className = 'ghost';
    copyBtn.textContent = msg('copy');
    copyBtn.title = msg('copyNote');
    copyBtn.addEventListener('click', async () => {
      const result = await send({ t: 'copy-code', accountId: item.id });
      if (result?.code) {
        await navigator.clipboard.writeText(result.code);
        copyBtn.textContent = msg('copied');
        setTimeout(() => { copyBtn.textContent = msg('copy'); }, 1500);
      } else if (result?.error) {
        hintEl.hidden = false;
        hintEl.textContent = result.error === 'denied' ? deniedText(result.reason) : msg('errorConnect');
      }
    });
    row.append(fillBtn, copyBtn);
    li.append(who, issuer, row);
    listEl.appendChild(li);
  }
  if (found.canLink) {
    linkBox.hidden = false;
    linkBtn.textContent = msg('linkSite');
    linkNote.textContent = msg('linkExplain');
    linkBtn.onclick = async () => {
      linkBtn.disabled = true;
      const result = await send({ t: 'link' });
      linkBtn.disabled = false;
      if (result?.account) {
        linkBox.hidden = true;
        void render();
      } else if (result?.error) {
        linkNote.textContent = result.error === 'denied' ? deniedText(result.reason) : msg('errorConnect');
      }
    };
  }
}

optionsBtn.addEventListener('click', () => {
  void chrome.runtime.openOptionsPage();
});

document.addEventListener('DOMContentLoaded', () => void render());
void render();

export {};
