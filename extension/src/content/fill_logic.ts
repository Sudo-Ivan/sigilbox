// OTP input discovery and filling. Kept free of chrome.* so the unit tests
// can run it against happy-dom.

const OTP_PATTERN = /otp|code|token|2fa|verification|authenticator|totp|passcode/i;

export interface FoundField {
  input: HTMLInputElement;
  score: number;
}


function fieldHints(input: HTMLInputElement): string {
  return [
    input.autocomplete,
    input.inputMode,
    input.name,
    input.id,
    input.getAttribute('aria-label') ?? '',
    input.placeholder,
  ].join(' ');
}

export function findOtpInputs(root: Document | HTMLElement): HTMLInputElement[] {
  const inputs = Array.from(root.querySelectorAll('input')).filter((input) => {
    const type = (input.type || 'text').toLowerCase();
    return ['text', 'number', 'tel', 'password', ''].includes(type) && !input.disabled && !input.readOnly;
  });
  const scored: FoundField[] = [];
  for (const input of inputs) {
    const hints = fieldHints(input);
    let score = 0;
    if (/one-time-code/i.test(input.autocomplete)) score += 10;
    if (OTP_PATTERN.test(hints)) score += 5;
    const maxLength = input.maxLength;
    if (input.inputMode === 'numeric' && maxLength >= 4 && maxLength <= 8) score += 3;
    if (/numeric/.test(input.pattern || '') && maxLength >= 4 && maxLength <= 8) score += 2;
    if (score > 0) scored.push({ input, score });
  }
  if (scored.length > 0) {
    scored.sort((a, b) => b.score - a.score);
    return [scored[0]!.input];
  }
  // Split digit inputs: a group of single-character numeric inputs sharing a
  // name prefix or sitting in one container.
  const groups = new Map<Element, HTMLInputElement[]>();
  for (const input of inputs) {
    if (input.maxLength !== 1) continue;
    if (!(input.inputMode === 'numeric' || /numeric|^\[0-9\]/.test(input.pattern || '') || (input.type || '').toLowerCase() === 'number' || OTP_PATTERN.test(fieldHints(input)))) continue;
    const parent = input.parentElement;
    if (!parent) continue;
    const list = groups.get(parent) ?? [];
    list.push(input);
    groups.set(parent, list);
  }
  for (const group of groups.values()) {
    if (group.length >= 4 && group.length <= 8) return group;
  }
  return [];
}

// Controlled input frameworks keep their own value state. Setting the value
// through the native setter and then dispatching input/change is the standard
// bypass and works for React, Vue and plain pages.
export function fillInput(input: HTMLInputElement, value: string): boolean {
  const proto = Object.getPrototypeOf(input) as object;
  const descriptor = Object.getOwnPropertyDescriptor(proto, 'value');
  if (descriptor?.set) descriptor.set.call(input, value);
  else input.value = value;
  const win = input.ownerDocument.defaultView;
  const ctor = win?.Event ?? Event;
  input.dispatchEvent(new ctor('input', { bubbles: true }));
  input.dispatchEvent(new ctor('change', { bubbles: true }));
  return input.value === value;
}

// Returns how many input boxes received digits (1 for a single field, or the
// digit count for split inputs).
export function fillOtp(root: Document | HTMLElement, code: string): { filled: boolean; count: number } {
  const targets = findOtpInputs(root);
  if (targets.length === 0) return { filled: false, count: 0 };
  if (targets.length === 1) {
    return { filled: fillInput(targets[0]!, code), count: 1 };
  }
  let count = 0;
  for (let i = 0; i < targets.length && i < code.length; i++) {
    if (fillInput(targets[i]!, code[i]!)) count++;
  }
  return { filled: count === targets.length, count };
}
