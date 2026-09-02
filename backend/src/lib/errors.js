export class AppError extends Error {
  constructor(code, message, status = 400) {
    super(message);
    this.code = code;
    this.status = status;
  }
}

export class NotFoundError extends AppError {
  constructor(resource) {
    super('NOT_FOUND', `${resource} not found`, 404);
  }
}

export class UnauthorizedError extends AppError {
  constructor(msg = 'Unauthorized') {
    super('UNAUTHORIZED', msg, 401);
  }
}

export class DeniedError extends AppError {
  constructor(code, msg) {
    super(code, msg, 422);
  }
}

export function errorResponse(c, err) {
  if (err instanceof AppError) {
    return c.json({ error: err.code, message: err.message }, err.status);
  }
  console.error("DEBUG ERROR:", err, err.stack);
  return c.json({ error: 'INTERNAL_ERROR', message: err.message, stack: err.stack }, 500);
}
