import { wordlist } from '../crypto/wordlist';
import { validateBridgeUrl } from '../protocol/url';
import { parsePairingUri } from '../crypto/pairing';

function msg(key: string): string {
  return chrome.i18n.getMessage(key) || key;
}

function send(message: object): Promise<any> {
  return chrome.runtime.sendMessage(message);
}

document.documentElement.dir = /^(ar|he|fa|ur)/.test(chrome.i18n.getUILanguage()) ? 'rtl' : 'ltr';
for (const el of Array.from(document.querySelectorAll('[data-i18n]'))) {
  el.textContent = msg((el as HTMLElement).dataset.i18n!);
}

const urlInput = document.getElementById('url') as HTMLInputElement;
const urlNote = document.getElementById('urlnote')!;
const suggestBox = document.getElementById('suggest') as HTMLInputElement;
const pairState = document.getElementById('pairstate')!;
const wordInputs = Array.from(document.querySelectorAll<HTMLInputElement>('.word'));
const datalist = document.getElementById('wordlist')!;
const pairBtn = document.getElementById('pair') as HTMLButtonElement;
const forgetBtn = document.getElementById('forget') as HTMLButtonElement;
const confirmBox = document.getElementById('confirm')!;
const confirmNum = document.getElementById('confirmnum')!;
const qrPaste = document.getElementById('qrpaste') as HTMLInputElement;

let pastedAddress: string | null = null;

for (const word of wordlist) {
  const option = document.createElement('option');
  option.value = word;
  datalist.appendChild(option);
}

const wordSet = new Set(wordlist);
for (const input of wordInputs) {
  input.addEventListener('input', () => {
    const value = input.value.trim().toLowerCase();
    pastedAddress = null;
    input.classList.toggle('invalid', value.length > 0 && !wordSet.has(value));
  });
}

async function refresh() {
  const settings = await send({ t: 'get-settings' });
  urlInput.value = settings.bridgeUrl ?? '';
  suggestBox.checked = settings.suggestOnLoad === true;
  pairState.textContent = settings.paired ? msg('pairedYes') : msg('pairedNo');
  forgetBtn.hidden = !settings.paired;
}

urlInput.addEventListener('change', async () => {
  try {
    validateBridgeUrl(urlInput.value.trim());
    await send({ t: 'set-settings', bridgeUrl: urlInput.value.trim() });
    urlNote.textContent = msg('urlSaved');
    urlNote.className = 'note ok';
  } catch (error) {
    urlNote.textContent = (error as Error).message;
    urlNote.className = 'note error';
  }
});

suggestBox.addEventListener('change', async () => {
  if (suggestBox.checked) {
    try {
      const granted = await chrome.permissions.request({ origins: ['<all_urls>'] });
      if (!granted) {
        suggestBox.checked = false;
        return;
      }
    } catch {
      suggestBox.checked = false;
      return;
    }
  }
  await send({ t: 'set-settings', suggestOnLoad: suggestBox.checked });
});

qrPaste.addEventListener('change', () => {
  try {
    const payload = parsePairingUri(qrPaste.value.trim());
    const first = payload.addresses[0];
    pastedAddress = first ? `${first.host}:${first.port}` : null;
    wordInputs.forEach((input, index) => {
      input.value = payload.words[index] ?? '';
      input.classList.remove('invalid');
    });
    qrPaste.value = '';
  } catch {
    qrPaste.classList.add('invalid');
    setTimeout(() => qrPaste.classList.remove('invalid'), 1500);
  }
});

pairBtn.addEventListener('click', async () => {
  const words = wordInputs.map((input) => input.value.trim().toLowerCase());
  if (words.some((w) => !wordSet.has(w))) {
    pairState.textContent = msg('badWords');
    return;
  }
  pairBtn.disabled = true;
  pairState.textContent = msg('pairWaiting');
  const result = await send({ t: 'pair', words: words.join('-'), address: pastedAddress ?? undefined });
  pastedAddress = null;
  pairBtn.disabled = false;
  if (result?.error) {
    pairState.textContent = msg(result.error === 'badWords' ? 'badWords' : 'pairingFailed');
    confirmBox.hidden = true;
    return;
  }
  confirmNum.textContent = result.confirmation ?? '????';
  confirmBox.hidden = false;
  pairState.textContent = msg('pairDone');
  void refresh();
});

forgetBtn.addEventListener('click', async () => {
  await send({ t: 'forget' });
  confirmBox.hidden = true;
  void refresh();
});

void refresh();

export {};


const pcOff = document.getElementById('pc-off')!;
const pcOn = document.getElementById('pc-on')!;
const pcNote = document.getElementById('pc-note')!;
const pcNew = document.getElementById('pc-new') as HTMLInputElement;
const pcNew2 = document.getElementById('pc-new2') as HTMLInputElement;

async function pcRefresh() {
  const state = await send({ t: 'passcode-status' });
  pcOff.hidden = state.protected === true;
  pcOn.hidden = state.protected !== true;
}

function pcSay(text: string, bad = false) {
  pcNote.textContent = text;
  pcNote.className = bad ? 'note error' : 'note ok';
}

document.getElementById('pc-set')!.addEventListener('click', async () => {
  if (pcNew.value.length < 8) {
    pcSay(msg('passcodeTooShort'), true);
    return;
  }
  if (pcNew.value !== pcNew2.value) {
    pcSay(msg('passcodeMismatch'), true);
    return;
  }
  const result = await send({ t: 'passcode-protect', passcode: pcNew.value });
  pcNew.value = '';
  pcNew2.value = '';
  pcSay(msg(result?.error ? 'errorInternal' : 'passcodeDone'), !!result?.error);
  void pcRefresh();
});

document.getElementById('pc-remove')!.addEventListener('click', async () => {
  const current = window.prompt(msg('passcodeCurrent'));
  if (!current) return;
  const result = await send({ t: 'passcode-unprotect', passcode: current });
  pcSay(msg(result?.error ? 'passcodeWrong' : 'passcodeDone'), !!result?.error);
  void pcRefresh();
});

void pcRefresh();
