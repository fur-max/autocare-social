import { mkdir, writeFile, unlink, rm } from 'node:fs/promises';
import path from 'node:path';
import { randomUUID } from 'node:crypto';
import type { Bucket } from '@google-cloud/storage';
import { AppError } from '../utils/errors';

export type UploadKind = 'vehicle' | 'post' | 'avatar' | 'document';

export interface StoredFile {
  url: string;
  path: string;
  contentType: string;
  size: number;
}

export interface FileStorage {
  save(ownerId: string, kind: UploadKind, buffer: Buffer, contentType: string): Promise<StoredFile>;
  remove(storedPath: string): Promise<void>;
  /** Removes every file uploaded by a user (account deletion). */
  removeAllForOwner(ownerId: string): Promise<void>;
}

const SIGNATURES: Array<{ type: string; ext: string; test: (b: Buffer) => boolean }> = [
  { type: 'image/jpeg', ext: 'jpg', test: (b) => b.length > 3 && b[0] === 0xff && b[1] === 0xd8 && b[2] === 0xff },
  { type: 'image/png', ext: 'png', test: (b) => b.length > 8 && b.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a])) },
  { type: 'image/webp', ext: 'webp', test: (b) => b.length > 12 && b.toString('ascii', 0, 4) === 'RIFF' && b.toString('ascii', 8, 12) === 'WEBP' },
  { type: 'image/heic', ext: 'heic', test: (b) => b.length > 12 && b.toString('ascii', 4, 8) === 'ftyp' && /^(heic|heix|mif1|msf1)$/.test(b.toString('ascii', 8, 12)) },
  { type: 'application/pdf', ext: 'pdf', test: (b) => b.length > 5 && b.toString('ascii', 0, 5) === '%PDF-' },
];

const ALLOWED: Record<UploadKind, string[]> = {
  vehicle: ['image/jpeg', 'image/png', 'image/webp', 'image/heic'],
  post: ['image/jpeg', 'image/png', 'image/webp', 'image/heic'],
  avatar: ['image/jpeg', 'image/png', 'image/webp', 'image/heic'],
  document: ['image/jpeg', 'image/png', 'image/webp', 'application/pdf'],
};

/**
 * Detects the real file type from magic bytes. The client-declared MIME type and file name
 * are ignored, so a script renamed to .jpg is rejected.
 */
export function sniffFileType(buffer: Buffer, kind: UploadKind): { type: string; ext: string } {
  const sig = SIGNATURES.find((s) => s.test(buffer));
  if (!sig || !ALLOWED[kind].includes(sig.type)) {
    throw new AppError('UNSUPPORTED_MEDIA_TYPE', `Unsupported file type for ${kind}`);
  }
  return { type: sig.type, ext: sig.ext };
}

/** Development storage on local disk, served by the API under /uploads. */
export class LocalFileStorage implements FileStorage {
  constructor(
    private readonly rootDir: string,
    private readonly publicBaseUrl: string,
  ) {}

  async save(ownerId: string, kind: UploadKind, buffer: Buffer): Promise<StoredFile> {
    const { type, ext } = sniffFileType(buffer, kind);
    const rel = path.posix.join(kind, ownerId, `${randomUUID()}.${ext}`);
    const abs = path.join(this.rootDir, rel);
    await mkdir(path.dirname(abs), { recursive: true });
    await writeFile(abs, buffer);
    return { url: `${this.publicBaseUrl.replace(/\/$/, '')}/uploads/${rel}`, path: rel, contentType: type, size: buffer.length };
  }

  async remove(storedPath: string): Promise<void> {
    const abs = path.resolve(this.rootDir, storedPath);
    if (!abs.startsWith(path.resolve(this.rootDir))) return; // path traversal guard
    await unlink(abs).catch(() => undefined);
  }

  async removeAllForOwner(ownerId: string): Promise<void> {
    if (!/^[A-Za-z0-9_-]+$/.test(ownerId)) return;
    for (const kind of Object.keys(ALLOWED)) {
      await rm(path.join(this.rootDir, kind, ownerId), { recursive: true, force: true });
    }
  }
}

/** Firebase Storage bucket (Cloud Storage). Objects get an unguessable download token. */
export class FirebaseFileStorage implements FileStorage {
  constructor(private readonly bucket: Bucket) {}

  async save(ownerId: string, kind: UploadKind, buffer: Buffer): Promise<StoredFile> {
    const { type, ext } = sniffFileType(buffer, kind);
    const objectPath = `${kind}/${ownerId}/${randomUUID()}.${ext}`;
    const token = randomUUID();
    await this.bucket.file(objectPath).save(buffer, {
      contentType: type,
      resumable: false,
      metadata: { metadata: { firebaseStorageDownloadTokens: token, ownerId } },
    });
    const host = process.env.FIREBASE_STORAGE_EMULATOR_HOST
      ? `http://${process.env.FIREBASE_STORAGE_EMULATOR_HOST}`
      : 'https://firebasestorage.googleapis.com';
    const url = `${host}/v0/b/${this.bucket.name}/o/${encodeURIComponent(objectPath)}?alt=media&token=${token}`;
    return { url, path: objectPath, contentType: type, size: buffer.length };
  }

  async remove(storedPath: string): Promise<void> {
    await this.bucket.file(storedPath).delete({ ignoreNotFound: true });
  }

  async removeAllForOwner(ownerId: string): Promise<void> {
    for (const kind of Object.keys(ALLOWED)) await this.bucket.deleteFiles({ prefix: kind + '/' + ownerId + '/' });
  }
}
