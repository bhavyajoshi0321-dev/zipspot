import crypto from 'crypto';
import type { IncomingMessage, ServerResponse } from 'http';

export interface ApiRequest extends IncomingMessage {
  body?: Record<string, unknown>;
}

const DEFAULT_TEST_KEY_ID = 'rzp_test_zipspot2026';
const DEFAULT_TEST_KEY_SECRET = 'secret_test_zipspot2026';

export function getRazorpayConfig() {
  return {
    keyId: process.env.RAZORPAY_KEY_ID || DEFAULT_TEST_KEY_ID,
    keySecret: process.env.RAZORPAY_KEY_SECRET || DEFAULT_TEST_KEY_SECRET,
  };
}

export function sendJson(res: ServerResponse, statusCode: number, payload: unknown) {
  res.writeHead(statusCode, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify(payload));
}

export function readJsonBody(req: ApiRequest): Promise<Record<string, unknown>> {
  if (req.body && typeof req.body === 'object') {
    return Promise.resolve(req.body);
  }
  return new Promise((resolve, reject) => {
    let raw = '';
    req.on('data', (chunk) => {
      raw += chunk;
    });
    req.on('end', () => {
      try {
        resolve(raw ? (JSON.parse(raw) as Record<string, unknown>) : {});
      } catch (err) {
        reject(err);
      }
    });
    req.on('error', reject);
  });
}

export async function handleCreateOrder(req: ApiRequest, res: ServerResponse) {
  if (req.method !== 'POST') {
    sendJson(res, 405, { error: 'Method not allowed' });
    return;
  }

  try {
    const data = await readJsonBody(req);
    const amountInRupees = Number(data.amount);
    if (!Number.isFinite(amountInRupees) || amountInRupees <= 0) {
      sendJson(res, 400, { error: 'Valid positive amount is required' });
      return;
    }

    const { keyId } = getRazorpayConfig();
    const amountInPaise = Math.round(amountInRupees * 100);
    const orderId = `order_test_${Date.now()}_${Math.random().toString(36).slice(2, 8)}`;

    sendJson(res, 200, {
      success: true,
      orderId,
      amount: amountInPaise,
      amountInRupees,
      currency: 'INR',
      keyId,
      notes: {
        facilityId: data.facilityId,
        slotCode: data.slotCode,
        environment: 'Razorpay Test Mode',
      },
    });
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Invalid request payload';
    sendJson(res, 500, { error: msg });
  }
}

export async function handleSignTestPayment(req: ApiRequest, res: ServerResponse) {
  if (req.method !== 'POST') {
    sendJson(res, 405, { success: false, error: 'Method not allowed' });
    return;
  }

  try {
    const data = await readJsonBody(req);
    const orderId = typeof data.orderId === 'string' ? data.orderId : '';
    const paymentId = typeof data.paymentId === 'string' ? data.paymentId : '';

    if (!orderId || !paymentId) {
      sendJson(res, 400, { success: false, error: 'orderId and paymentId are required' });
      return;
    }

    const { keyId, keySecret } = getRazorpayConfig();
    // Guard: never sign non-test payments or live keys on this sandbox helper
    if (!keyId.startsWith('rzp_test_') || !orderId.startsWith('order_test_')) {
      sendJson(res, 403, { success: false, error: 'Test signing is restricted to Razorpay test orders' });
      return;
    }

    const signature = crypto
      .createHmac('sha256', keySecret)
      .update(`${orderId}|${paymentId}`)
      .digest('hex');

    sendJson(res, 200, {
      success: true,
      signature,
      orderId,
      paymentId,
    });
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Invalid request payload';
    sendJson(res, 500, { success: false, error: msg });
  }
}

export async function handleVerifyPayment(req: ApiRequest, res: ServerResponse) {
  if (req.method !== 'POST') {
    sendJson(res, 405, { success: false, error: 'Method not allowed' });
    return;
  }

  try {
    const data = await readJsonBody(req);
    const reservationId = data.reservationId;
    const razorpayOrderId = typeof data.razorpayOrderId === 'string' ? data.razorpayOrderId : '';
    const razorpayPaymentId = typeof data.razorpayPaymentId === 'string' ? data.razorpayPaymentId : '';
    const razorpaySignature = typeof data.razorpaySignature === 'string' ? data.razorpaySignature : '';

    if (!razorpayOrderId || !razorpayPaymentId || !razorpaySignature) {
      sendJson(res, 400, { success: false, error: 'Missing payment verification parameters' });
      return;
    }

    const { keySecret } = getRazorpayConfig();
    const generatedSignature = crypto
      .createHmac('sha256', keySecret)
      .update(`${razorpayOrderId}|${razorpayPaymentId}`)
      .digest('hex');

    let isValid = false;
    if (razorpaySignature.length === generatedSignature.length) {
      isValid = crypto.timingSafeEqual(
        Buffer.from(generatedSignature, 'utf-8'),
        Buffer.from(razorpaySignature, 'utf-8')
      );
    }

    if (!isValid) {
      sendJson(res, 400, { success: false, error: 'Invalid Razorpay payment signature.' });
      return;
    }

    sendJson(res, 200, {
      success: true,
      message: 'Razorpay test payment verified successfully.',
      reservationId,
      orderId: razorpayOrderId,
      paymentId: razorpayPaymentId,
    });
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Invalid request payload';
    sendJson(res, 500, { success: false, error: msg });
  }
}

export function verifyWebhookSignature(rawBody: string, signature: string, secret: string): boolean {
  if (!rawBody || !signature || !secret) return false;
  const expected = crypto.createHmac('sha256', secret).update(rawBody).digest('hex');
  if (signature.length !== expected.length) return false;
  return crypto.timingSafeEqual(Buffer.from(expected, 'utf-8'), Buffer.from(signature, 'utf-8'));
}

export async function handleRazorpayWebhook(req: ApiRequest, res: ServerResponse) {
  if (req.method !== 'POST') {
    sendJson(res, 405, { success: false, error: 'Method not allowed' });
    return;
  }

  try {
    const secret = process.env.RAZORPAY_WEBHOOK_SECRET || '';
    if (!secret) {
      sendJson(res, 503, { success: false, error: 'Webhook secret not configured' });
      return;
    }

    const rawBody =
      req.body && typeof req.body === 'object'
        ? JSON.stringify(req.body)
        : await new Promise<string>((resolve, reject) => {
            let raw = '';
            req.on('data', (chunk) => {
              raw += chunk;
            });
            req.on('end', () => resolve(raw));
            req.on('error', reject);
          });

    const sigHeader = req.headers['x-razorpay-signature'];
    const signature = Array.isArray(sigHeader) ? sigHeader[0] : sigHeader || '';

    if (!verifyWebhookSignature(rawBody, signature, secret)) {
      sendJson(res, 401, { success: false, error: 'Invalid webhook signature' });
      return;
    }

    const event = JSON.parse(rawBody || '{}') as { event?: string };
    sendJson(res, 200, { received: true, event: event.event || 'unknown' });
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : 'Webhook processing failed';
    sendJson(res, 500, { success: false, error: msg });
  }
}
