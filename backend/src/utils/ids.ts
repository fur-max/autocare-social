import { randomBytes } from 'node:crypto';

const ALPHABET = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

/** 20-char random id, same shape as Firestore auto IDs. */
export function newId(): string {
  const bytes = randomBytes(20);
  let id = '';
  for (let i = 0; i < 20; i++) id += ALPHABET[bytes[i]! % ALPHABET.length];
  return id;
}
