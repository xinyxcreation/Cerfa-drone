import { FastifyReply, FastifyRequest } from "fastify";

import { AuthorizationError } from "../errors/AuthorizationError.js";

import {
  DocumentService,
  CreateDocumentInput,
  UpdateDocumentInput,
} from "../services/DocumentService.js";

interface AuthPayload {
  sub: string;
  company_id: string;
  role: string;
}

export class DocumentController {
  private readonly service = new DocumentService();

  private checkManagementAccess(role: string): void {
    if (role !== "OWNER" && role !== "MANAGER") {
      throw new AuthorizationError(
        "Vous n’avez pas l’autorisation de gérer les documents.",
      );
    }
  }

  // ============================================================
  // TYPES DE DOCUMENTS
  // ============================================================

  public async types(
    request: FastifyRequest,
    reply: FastifyReply,
  ): Promise<void> {
    const payload = await request.jwtVerify<AuthPayload>();

    this.checkManagementAccess(payload.role);

    const types = await this.service.getTypes();

    reply.send({
      success: true,
      document_types: types,
    });
  }

  // ============================================================
  // DOCUMENTS DE L'ENTREPRISE
  // ============================================================

  public async list(
    request: FastifyRequest,
    reply: FastifyReply,
  ): Promise<void> {
    const payload = await request.jwtVerify<AuthPayload>();

    this.checkManagementAccess(payload.role);

    const documents = await this.service.getCompanyDocuments(
      payload.company_id,
    );

    reply.send({
      success: true,
      documents,
    });
  }

  // ============================================================
  // DOCUMENT PAR ID
  // ============================================================

  public async getById(
    request: FastifyRequest,
    reply: FastifyReply,
  ): Promise<void> {
    const payload = await request.jwtVerify<AuthPayload>();

    this.checkManagementAccess(payload.role);

    const { documentId } = request.params as {
      documentId: string;
    };

    const document = await this.service.getById(payload.company_id, documentId);

    reply.send({
      success: true,
      document,
    });
  }

  // ============================================================
  // CRÉER UN DOCUMENT
  // ============================================================

  public async create(
    request: FastifyRequest,
    reply: FastifyReply,
  ): Promise<void> {
    const payload = await request.jwtVerify<AuthPayload>();

    this.checkManagementAccess(payload.role);

    const rawBody = request.body as Record<string, unknown>;

    const body: CreateDocumentInput = {
      entityTypeId: String(rawBody.entity_type_id ?? ""),
      entityId: String(rawBody.entity_id ?? ""),
      documentTypeId: String(rawBody.document_type_id ?? ""),
      reference:
        rawBody.reference === null || rawBody.reference === undefined
          ? null
          : String(rawBody.reference),
      issuedAt:
        rawBody.issued_at === null ||
        rawBody.issued_at === undefined ||
        rawBody.issued_at === ""
          ? null
          : new Date(String(rawBody.issued_at)),
      expiresAt: new Date(String(rawBody.expires_at)),
      reminderDays:
        rawBody.reminder_days === null ||
        rawBody.reminder_days === undefined ||
        rawBody.reminder_days === ""
          ? null
          : Number(rawBody.reminder_days),
      notes:
        rawBody.notes === null || rawBody.notes === undefined
          ? null
          : String(rawBody.notes),
    };

    const id = await this.service.create(
      payload.company_id,
      payload.role,
      body,
    );

    reply.code(201).send({
      success: true,
      id,
    });
  }

  // ============================================================
  // MODIFIER UN DOCUMENT
  // ============================================================

  public async update(
    request: FastifyRequest,
    reply: FastifyReply,
  ): Promise<void> {
    const payload = await request.jwtVerify<AuthPayload>();

    this.checkManagementAccess(payload.role);

    const { documentId } = request.params as {
      documentId: string;
    };

    const rawBody = request.body as Record<string, unknown>;

    const body: UpdateDocumentInput = {};

    if ("document_type_id" in rawBody) {
      body.documentTypeId =
        rawBody.document_type_id == null
          ? undefined
          : String(rawBody.document_type_id);
    }

    if ("reference" in rawBody) {
      body.reference =
        rawBody.reference == null ? null : String(rawBody.reference);
    }

    if ("issued_at" in rawBody) {
      body.issuedAt =
        rawBody.issued_at == null || rawBody.issued_at === ""
          ? null
          : new Date(String(rawBody.issued_at));
    }

    if ("expires_at" in rawBody) {
      body.expiresAt =
        rawBody.expires_at == null || rawBody.expires_at === ""
          ? undefined
          : new Date(String(rawBody.expires_at));
    }

    if ("reminder_days" in rawBody) {
      body.reminderDays =
        rawBody.reminder_days == null || rawBody.reminder_days === ""
          ? null
          : Number(rawBody.reminder_days);
    }

    if ("is_valid" in rawBody) {
      body.isValid = Boolean(rawBody.is_valid);
    }

    if ("notes" in rawBody) {
      body.notes = rawBody.notes == null ? null : String(rawBody.notes);
    }

    await this.service.update(
      payload.company_id,
      payload.role,
      documentId,
      body,
    );

    reply.send({
      success: true,
    });
  }

  // ============================================================
  // UPLOAD FICHIER
  // ============================================================

  public async uploadFile(
    request: FastifyRequest,
    reply: FastifyReply,
  ): Promise<void> {
    const payload = await request.jwtVerify<AuthPayload>();

    this.checkManagementAccess(payload.role);

    const { documentId } = request.params as {
      documentId: string;
    };

    const file = await request.file();

    if (!file) {
      reply.code(400).send({
        success: false,
        message: "Aucun fichier fourni.",
      });
      return;
    }

    const document = await this.service.uploadFile(
      payload.company_id,
      payload.role,
      documentId,
      file.file,
      file.filename,
      file.mimetype,
    );

    reply.send({
      success: true,
      document,
    });
  }

  // ============================================================
  // TÉLÉCHARGER / AFFICHER FICHIER
  // ============================================================

  public async downloadFile(
    request: FastifyRequest,
    reply: FastifyReply,
  ): Promise<void> {
    const payload = await request.jwtVerify<AuthPayload>();

    this.checkManagementAccess(payload.role);

    const { documentId } = request.params as {
      documentId: string;
    };

    const file = await this.service.openFile(
      payload.company_id,
      payload.role,
      documentId,
    );

    return reply
      .type(file.mimeType)
      .header(
        "Content-Disposition",
        `inline; filename="${file.originalName.replace(/"/g, "")}"`,
      )
      .header("Content-Length", file.size)
      .send(file.stream);
  }

  // ============================================================
  // SUPPRIMER FICHIER
  // ============================================================

  public async removeFile(
    request: FastifyRequest,
    reply: FastifyReply,
  ): Promise<void> {
    const payload = await request.jwtVerify<AuthPayload>();

    this.checkManagementAccess(payload.role);

    const { documentId } = request.params as {
      documentId: string;
    };

    await this.service.removeFile(payload.company_id, payload.role, documentId);

    reply.send({
      success: true,
    });
  }

  // ============================================================
  // SUPPRIMER UN DOCUMENT
  // ============================================================

  public async delete(
    request: FastifyRequest,
    reply: FastifyReply,
  ): Promise<void> {
    const payload = await request.jwtVerify<AuthPayload>();

    this.checkManagementAccess(payload.role);

    const { documentId } = request.params as {
      documentId: string;
    };

    await this.service.delete(payload.company_id, payload.role, documentId);

    reply.send({
      success: true,
    });
  }
}
