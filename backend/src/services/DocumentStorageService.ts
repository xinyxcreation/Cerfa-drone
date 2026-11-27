import { randomUUID } from "node:crypto";
import { createReadStream } from "node:fs";
import { mkdir, rm, stat } from "node:fs/promises";
import path from "node:path";
import { pipeline } from "node:stream/promises";

export interface StoredDocumentFile {
  originalName: string;
  storedName: string;
  storagePath: string;
  mimeType: string;
  size: number;
}

export interface StoredDocumentFileStream {
  stream: ReturnType<typeof createReadStream>;
  mimeType: string;
  size: number;
  originalName: string;
}

const ALLOWED_MIME_TYPES = new Map<string, string>([
  ["application/pdf", ".pdf"],
  ["image/jpeg", ".jpg"],
  ["image/png", ".png"],
]);

export class DocumentStorageService {
  private readonly rootPath: string;

  constructor(rootPath: string) {
    this.rootPath = path.resolve(rootPath);
  }

  async ensureRoot(): Promise<void> {
    await mkdir(this.rootPath, {
      recursive: true,
    });
  }

  async save(
    stream: NodeJS.ReadableStream,
    originalName: string,
    mimeType: string,
    documentId: string,
  ): Promise<StoredDocumentFile> {
    const extension = ALLOWED_MIME_TYPES.get(mimeType);

    if (!extension) {
      throw new Error(
        "Type de fichier non autorisé. Formats acceptés : PDF, JPG/JPEG, PNG.",
      );
    }

    await this.ensureRoot();

    const safeDocumentId = this.validateSegment(documentId);
    const directory = path.join(this.rootPath, safeDocumentId);

    await mkdir(directory, {
      recursive: true,
    });

    const storedName = `${randomUUID()}${extension}`;
    const absolutePath = path.join(directory, storedName);

    const relativePath = path
      .relative(this.rootPath, absolutePath)
      .split(path.sep)
      .join("/");

    const output = await import("node:fs").then(({ createWriteStream }) =>
      createWriteStream(absolutePath, {
        flags: "wx",
      }),
    );

    try {
      await pipeline(stream, output);

      const information = await stat(absolutePath);

      return {
        originalName: this.sanitizeOriginalName(originalName),
        storedName,
        storagePath: relativePath,
        mimeType,
        size: information.size,
      };
    } catch (error) {
      await rm(absolutePath, {
        force: true,
      }).catch(() => undefined);

      throw error;
    }
  }

  async open(
    storagePath: string,
    mimeType: string,
    originalName: string,
  ): Promise<StoredDocumentFileStream> {
    const absolutePath = this.resolveStoragePath(storagePath);
    const information = await stat(absolutePath);

    if (!information.isFile()) {
      throw new Error("Le fichier demandé n'est pas un fichier.");
    }

    const stream = createReadStream(absolutePath);

    return {
      stream,
      mimeType,
      size: information.size,
      originalName: this.sanitizeOriginalName(originalName),
    };
  }

  async remove(storagePath: string | null): Promise<void> {
    if (!storagePath) {
      return;
    }

    const absolutePath = this.resolveStoragePath(storagePath);

    await rm(absolutePath, {
      force: true,
    });

    const parent = path.dirname(absolutePath);

    if (parent !== this.rootPath) {
      await rm(parent, {
        recursive: true,
        force: true,
      }).catch(() => undefined);
    }
  }

  private resolveStoragePath(storagePath: string): string {
    const normalized = path.normalize(storagePath);

    if (
      path.isAbsolute(storagePath) ||
      normalized.startsWith(`..${path.sep}`) ||
      normalized === ".."
    ) {
      throw new Error("Chemin de stockage invalide.");
    }

    const absolutePath = path.resolve(this.rootPath, normalized);

    if (
      absolutePath !== this.rootPath &&
      !absolutePath.startsWith(`${this.rootPath}${path.sep}`)
    ) {
      throw new Error("Chemin de stockage invalide.");
    }

    return absolutePath;
  }

  private validateSegment(value: string): string {
    if (!/^[0-9a-fA-F-]{1,128}$/.test(value)) {
      throw new Error("Identifiant de document invalide.");
    }

    return value;
  }

  private sanitizeOriginalName(value: string): string {
    const baseName = path.basename(value).replace(/[\r\n]/g, "");

    if (!baseName) {
      return "document";
    }

    return baseName.slice(0, 255);
  }
}
