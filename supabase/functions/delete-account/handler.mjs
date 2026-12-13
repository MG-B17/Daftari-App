const UUID_REGEX =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
const MIN_CONFIRMATION_TOKEN_LENGTH = 32;
export const RECEIPT_TTL_MS = 24 * 60 * 60 * 1000;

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

function isReceiptExpired(receipt, currentTimeMs) {
  if (!receipt || typeof receipt !== 'object') return true;
  if (typeof receipt.expires_at !== 'string' || receipt.expires_at.length === 0) {
    return true;
  }
  const expiresAtMs = Date.parse(receipt.expires_at);
  return !Number.isFinite(expiresAtMs) || expiresAtMs <= currentTimeMs;
}

/**
 * Creates a platform-agnostic HTTP handler for authenticated self-service
 * account deletion with two-phase durable recovery receipts and strict
 * 24-hour receipt expiration.
 *
 * Security & durability invariants:
 * - Target account ID and email are ALWAYS derived from the verified caller JWT
 *   via `getUserByJwt(jwt)` and NEVER accepted from the request body.
 * - Password verification runs server-side before writing a pending receipt or
 *   calling `deleteUser`.
 * - A `pending` recovery receipt (`request_id`, `sha256(token)`) is persisted
 *   BEFORE `deleteUser`. If persisting the pending receipt fails, `deleteUser`
 *   is NOT invoked.
 * - After hard deletion succeeds, the receipt is marked `completed` and
 *   `target_user_id` is cleared so completed receipts store zero PII.
 * - If a response is lost, the process crashes, or marking `completed` fails
 *   after `deleteUser`, a retry with the same `(request_id, token)` reconciles
 *   via `userExists` and confirms deletion so the client finishes local erasure.
 * - Expired receipts (`expires_at <= now`) are treated as non-existent on every
 *   read regardless of background pruning.
 */
export function createDeleteAccountHandler(deps) {
  const {
    pruneExpiredConfirmations,
    findConfirmation,
    beginConfirmation,
    completeConfirmation,
    cancelPendingConfirmation = async () => {},
    userExists,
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
    const currentTimeMs = now().getTime();
    const currentTimeIso = new Date(currentTimeMs).toISOString();

    try {
      await pruneExpiredConfirmations(currentTimeIso);
    } catch {
      // Best-effort pruning; lookup independently enforces expires_at > now.
    }

    let existingConfirmation = null;
    try {
      existingConfirmation = await findConfirmation(requestId, currentTimeIso);
    } catch {
      return jsonResponse({ error: 'server_error' }, 500);
    }

    // Enforce expiry on every read regardless of storage filtering or cron state.
    if (
      existingConfirmation &&
      isReceiptExpired(existingConfirmation, currentTimeMs)
    ) {
      existingConfirmation = null;
    }

    if (existingConfirmation) {
      if (!constantTimeEqualHex(existingConfirmation.token_hash, tokenHash)) {
        return jsonResponse({ error: 'forbidden' }, 403);
      }

      const receiptStatus = existingConfirmation.status ?? 'completed';
      if (receiptStatus === 'completed') {
        return jsonResponse(
          {
            status: 'deleted',
            already_deleted: true,
            deleted_at: existingConfirmation.deleted_at,
          },
          200,
        );
      }

      // Pending receipt: reconcile whether auth deletion already occurred
      // (e.g. crash or receipt-completion write failure after deleteUser).
      let stillExists;
      try {
        stillExists = await userExists(existingConfirmation.target_user_id);
      } catch {
        return jsonResponse({ error: 'status_check_failed' }, 503);
      }

      if (!stillExists) {
        const reconciledMs = now().getTime();
        const reconciledAtIso = new Date(reconciledMs).toISOString();
        const reconciledExpiresIso = new Date(
          reconciledMs + RECEIPT_TTL_MS,
        ).toISOString();
        try {
          await completeConfirmation({
            requestId,
            deletedAt: reconciledAtIso,
            expiresAt: reconciledExpiresIso,
          });
        } catch {
          // Pending receipt stays intact until a subsequent retry completes it.
        }
        return jsonResponse(
          {
            status: 'deleted',
            already_deleted: true,
            deleted_at: reconciledAtIso,
          },
          200,
        );
      }

      if (action === 'status') {
        return jsonResponse({ status: 'not_deleted' }, 200);
      }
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

    if (
      existingConfirmation &&
      existingConfirmation.target_user_id !== caller.id
    ) {
      return jsonResponse({ error: 'forbidden' }, 403);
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

    // Persist pending receipt BEFORE any destructive deletion so crashes,
    // lost responses, or receipt-completion failures stay recoverable.
    if (!existingConfirmation) {
      const beginMs = now().getTime();
      const createdAtIso = new Date(beginMs).toISOString();
      const expiresAtIso = new Date(beginMs + RECEIPT_TTL_MS).toISOString();
      try {
        await beginConfirmation({
          requestId,
          tokenHash,
          targetUserId: caller.id,
          createdAt: createdAtIso,
          expiresAt: expiresAtIso,
        });
      } catch {
        return jsonResponse({ error: 'receipt_write_failed' }, 500);
      }
    }

    try {
      await deleteUser(caller.id);
    } catch {
      try {
        const stillExists = await userExists(caller.id);
        if (stillExists) {
          await cancelPendingConfirmation(requestId);
        }
      } catch {
        // Keep pending receipt so a retry can reconcile cleanly.
      }
      return jsonResponse({ error: 'deletion_failed' }, 500);
    }

    const deletedMs = now().getTime();
    const deletedAtIso = new Date(deletedMs).toISOString();
    const completedExpiresIso = new Date(
      deletedMs + RECEIPT_TTL_MS,
    ).toISOString();
    try {
      await completeConfirmation({
        requestId,
        deletedAt: deletedAtIso,
        expiresAt: completedExpiresIso,
      });
    } catch {
      // Pending receipt is already durably stored; if the response is also
      // lost, retrying with (request_id, token) confirms deletion via
      // userExists === false and finalizes the receipt.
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
