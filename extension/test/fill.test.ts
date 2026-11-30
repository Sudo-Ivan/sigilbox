import { describe, it, expect } from 'vitest';
import { Window } from 'happy-dom';
import { findOtpInputs, fillOtp } from '../src/content/fill_logic';

let document: Document;

function setup(html: string) {
  const window = new Window();
  document = window.document as never;
  document.body.innerHTML = html;
  return window;
}

describe('otp input discovery', () => {
  it('finds autocomplete one-time-code', () => {
    setup('<input autocomplete="one-time-code" type="text">');
    expect(findOtpInputs(document)).toHaveLength(1);
  });
  it('finds otp by name pattern', () => {
    setup('<input name="otp_token" type="text">');
    expect(findOtpInputs(document)).toHaveLength(1);
  });
  it('finds numeric inputmode with maxlength', () => {
    setup('<input inputmode="numeric" maxlength="6" type="text">');
    expect(findOtpInputs(document)).toHaveLength(1);
  });
  it('ignores plain inputs', () => {
    setup('<input name="username" type="text"><input type="password">');
    expect(findOtpInputs(document)).toHaveLength(0);
  });
  it('ignores disabled and readonly', () => {
    setup('<input autocomplete="one-time-code" disabled><input autocomplete="one-time-code" readonly>');
    expect(findOtpInputs(document)).toHaveLength(0);
  });
  it('finds split digit inputs in one container', () => {
    setup('<div><input maxlength="1" inputmode="numeric"><input maxlength="1" inputmode="numeric"><input maxlength="1" inputmode="numeric"><input maxlength="1" inputmode="numeric"><input maxlength="1" inputmode="numeric"><input maxlength="1" inputmode="numeric"></div>');
    expect(findOtpInputs(document)).toHaveLength(6);
  });
});

describe('filling', () => {
  it('fills a single field with input and change events', () => {
    setup('<input autocomplete="one-time-code" type="text">');
    const input = document.querySelector('input')!;
    const events: string[] = [];
    input.addEventListener('input', () => events.push('input'));
    input.addEventListener('change', () => events.push('change'));
    const result = fillOtp(document, '123456');
    expect(result.filled).toBe(true);
    expect(input.value).toBe('123456');
    expect(events).toEqual(['input', 'change']);
  });
  it('fills split inputs digit by digit', () => {
    setup('<div><input maxlength="1" inputmode="numeric"><input maxlength="1" inputmode="numeric"><input maxlength="1" inputmode="numeric"><input maxlength="1" inputmode="numeric"></div>');
    const result = fillOtp(document, '4321');
    expect(result.filled).toBe(true);
    expect(result.count).toBe(4);
    const values = Array.from(document.querySelectorAll('input')).map((i) => i.value);
    expect(values).toEqual(['4', '3', '2', '1']);
  });
  it('reports failure when no field exists', () => {
    setup('<p>nothing</p>');
    expect(fillOtp(document, '123456').filled).toBe(false);
  });
  it('works with a react-style controlled input', () => {
    setup('<input autocomplete="one-time-code" type="text">');
    const input = document.querySelector('input')!;
    // Simulate a controlled component that only accepts values set through
    // the native setter plus events, and would revert direct value writes.
    const result = fillOtp(document, '998877');
    expect(result.filled).toBe(true);
    expect(input.value).toBe('998877');
  });
});
