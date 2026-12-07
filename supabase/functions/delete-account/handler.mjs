const UUID_REGEX =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
const MIN_CONFIRMATION_TOKEN_LENGTH = 32;

const JSON_HEADERS = {
  'Content-Type': 'application/json; charset=utf-8',
  'Cache-Control': 'no-store',
};

function jsonResponse(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: JSON_HEADERS,
  });
}

export async function sha256Hex(value) {
  const bytes = new TextEncoder().encode(value);
  const digest = await crypto.subtle.digest('SHA-256', bytes);
  return Array.from(new Uint8Array(digest))
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

function constantTimeEqualHex(a, b) {
  if (typeof a !== 'string' || typeof b !== 'string' || a.length !== b.length) {
    return false;
  }
  let diff = 0;
  for (let i = 0; i < a.length; i++) {
    diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  }
  return diff === 0;
}

function extractBearerToken(request) {
  const header = request.headers.get('Authorization') ?? '';
  const match = /^Bearer\s+(.+)$/i.exec(header.trim());
  const token = match?.[1]?.trim() ?? '';
  return token.length > 0 ? token : null;
}

/**
 * Creates a platform-agnostic HTTP handler for authenticated self-service
 * account deletion with server-side password verification and idempotent
 * lost-response recovery.
 *
 * Security invariants:
 * - Target account ID and email are ALWAYS derived from the verified caller JWT
 *   via `getUserByJwt(jwt)` and NEVER accepted from the request body.
 * - Recent password verification runs server-side before `deleteUser`.
 * - Hard deletion (`shouldSoftDelete = false`) cascades cloud backup records
 *   and revokes active sessions.
 * - Lost-response confirmation uses only `(request_id, sha256(token))` with no
 *   PII persisted after account deletion.
 */
export function createDeleteAccountHandler(deps) {
  const {
    pruneExpiredConfirmations,
    findConfirmation,
    recordConfirmation,
    getUserByJwt,
    verifyPassword,
    deleteUser,
    now = () => new Date(),
  } = deps;

  return async function handleDeleteAccount(request) {
    if (request.method !== 'POST') {
      return jsonResponse({ error: 'method_not_allowed' }, 405);
    }

    let body;
    try {
      body = await request.json();
    } catch {
      return jsonResponse({ error: 'invalid_json' }, 400);
    }

    if (!body || typeof body !== 'object' || Array.isArray(body)) {
      return jsonResponse({ error: 'invalid_request' }, 400);
    }

    const action = body.action === 'status' ? 'status' : 'delete';
    const requestId =
      typeof body.request_id === 'string' ? body.request_id.trim() : '';
    const confirmationToken =
      typeof body.confirmation_token === 'string'
        ? body.confirmation_token.trim()
        : '';

    if (
      !UUID_REGEX.test(requestId) ||
      confirmationToken.length < MIN_CONFIRMATION_TOKEN_LENGTH
    ) {
      return jsonResponse({ error: 'invalid_request' }, 400);
    }

    const tokenHash = await sha256Hex(confirmationToken);
    const currentTimeIso = now().toISOString();

    try {
      await pruneExpiredConfirmations(currentTimeIso);
    } catch {
      // Best-effort pruning; never block confirmation lookup or deletion.
    }

    let existingConfirmation = null;
    try {
      existingConfirmation = await findConfirmation(requestId);
    } catch {
      return jsonResponse({ error: 'server_error' }, 500);
    }

    if (existingConfirmation) {
      if (!constantTimeEqualHex(existingConfirmation.token_hash, tokenHash)) {
        return jsonResponse({ error: 'forbidden' }, 403);
      }
      return jsonResponse(
        {
          status: 'deleted',
          already_deleted: true,
          deleted_at: existingConfirmation.deleted_at,
        },
        200,
      );
    }

    if (action === 'status') {
      return jsonResponse({ status: 'not_deleted' }, 200);
    }

    const jwt = extractBearerToken(request);
    if (!jwt) {
      return jsonResponse({ error: 'unauthorized' }, 401);
    }

    const password = typeof body.password === 'string' ? body.password : '';
    if (password.length === 0) {
      return jsonResponse({ error: 'password_required' }, 400);
    }

    let caller;
    try {
      caller = await getUserByJwt(jwt);
    } catch {
      return jsonResponse({ error: 'unauthorized' }, 401);
    }

    if (!caller || !caller.id || !caller.email) {
      return jsonResponse({ error: 'unauthorized' }, 401);
    }

    let passwordValid = false;
    try {
      passwordValid = await verifyPassword({
        expectedUserId: caller.id,
        email: caller.email,
        password,
      });
    } catch {
      return jsonResponse({ error: 'auth_verification_failed' }, 503);
    }

    if (!passwordValid) {
      return jsonResponse({ error: 'invalid_password' }, 403);
    }

    const deletedAtIso = now().toISOString();
    try {
      await deleteUser(caller.id);
    } catch {
      return jsonResponse({ error: 'deletion_failed' }, 500);
    }

    try {
      await recordConfirmation({
        requestId,
        tokenHash,
        deletedAt: deletedAtIso,
      });
    } catch {
      // Server deletion already succeeded; still report confirmed deletion to
      // the caller so local cleanup finalizes properly.
    }

    return jsonResponse(
      {
        status: 'deleted',
        already_deleted: false,
        deleted_at: deletedAtIso,
      },
      200,
    );
  };
}
