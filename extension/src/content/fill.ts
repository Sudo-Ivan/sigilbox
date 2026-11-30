// Injected on demand by the background script with scripting.executeScript.
// Listens for fill requests and answers with a boolean and a count. Never
// submits forms, never sends page data anywhere.
import { fillOtp } from './fill_logic';

declare global {
  interface Window {
    __sigilboxFillLoaded?: boolean;
  }
}

if (!window.__sigilboxFillLoaded) {
  window.__sigilboxFillLoaded = true;
  chrome.runtime.onMessage.addListener((message, _sender, sendResponse) => {
    if (message?.t === 'sigilbox-fill' && typeof message.code === 'string') {
      sendResponse(fillOtp(document, message.code));
    }
    return true;
  });
}

export {};
