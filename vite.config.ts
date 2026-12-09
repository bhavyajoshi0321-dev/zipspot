import react from '@vitejs/plugin-react';
import { defineConfig } from 'vite';
import type { Plugin } from 'vite';
import crypto from 'crypto';

function razorpayDevServerPlugin(): Plugin {
  return {
    name: 'razorpay-dev-server',
    configureServer(server) {
      server.middlewares.use(async (req, res, next) => {
        const RAZORPAY_KEY_ID = process.env.RAZORPAY_KEY_ID || 'rzp_test_zipspot2026';
        const RAZORPAY_KEY_SECRET = process.env.RAZORPAY_KEY_SECRET || 'secret_test_zipspot2026';

        if (req.url === '/api/razorpay/create-order' && req.method === 'POST') {
          let body = '';
          req.on('data', chunk => { body += chunk; });
          req.on('end', () => {
            try {
              const data = JSON.parse(body || '{}');
              const amountInRupees = Number(data.amount);
              if (!amountInRupees || amountInRupees <= 0) {
                res.writeHead(400, { 'Content-Type': 'application/json' });
                res.end(JSON.stringify({ error: 'Valid positive amount is required' }));
                return;
              }

              const amountInPaise = Math.round(amountInRupees * 100);
              const orderId = `order_test_${Date.now()}_${Math.random().toString(36).slice(2, 8)}`;
              
              res.writeHead(200, { 'Content-Type': 'application/json' });
              res.end(JSON.stringify({
                success: true,
                orderId,
                amount: amountInPaise,
                amountInRupees,
                currency: 'INR',
                keyId: RAZORPAY_KEY_ID,
                notes: {
                  facilityId: data.facilityId,
                  slotCode: data.slotCode,
                  environment: 'Razorpay Test Mode'
                }
              }));
            } catch (err: any) {
              res.writeHead(500, { 'Content-Type': 'application/json' });
              res.end(JSON.stringify({ error: err.message }));
            }
          });
          return;
        }

        if (req.url === '/api/razorpay/sign-test-payment' && req.method === 'POST') {
          let body = '';
          req.on('data', chunk => { body += chunk; });
          req.on('end', () => {
            try {
              const data = JSON.parse(body || '{}');
              const { orderId, paymentId } = data;
              if (!orderId || !paymentId) {
                res.writeHead(400, { 'Content-Type': 'application/json' });
                res.end(JSON.stringify({ success: false, error: 'orderId and paymentId are required' }));
                return;
              }
              const signature = crypto
                .createHmac('sha256', RAZORPAY_KEY_SECRET)
                .update(`${orderId}|${paymentId}`)
                .digest('hex');

              res.writeHead(200, { 'Content-Type': 'application/json' });
              res.end(JSON.stringify({
                success: true,
                signature,
                orderId,
                paymentId
              }));
            } catch (err: any) {
              res.writeHead(500, { 'Content-Type': 'application/json' });
              res.end(JSON.stringify({ success: false, error: err.message }));
            }
          });
          return;
        }

        if (req.url === '/api/razorpay/verify-payment' && req.method === 'POST') {
          let body = '';
          req.on('data', chunk => { body += chunk; });
          req.on('end', async () => {
            try {
              const data = JSON.parse(body || '{}');
              const { reservationId, razorpayOrderId, razorpayPaymentId, razorpaySignature } = data;

              if (!razorpayOrderId || !razorpayPaymentId || !razorpaySignature) {
                res.writeHead(400, { 'Content-Type': 'application/json' });
                res.end(JSON.stringify({ success: false, error: 'Missing payment verification parameters' }));
                return;
              }

              // Server-side HMAC SHA256 signature verification
              const generatedSignature = crypto
                .createHmac('sha256', RAZORPAY_KEY_SECRET)
                .update(`${razorpayOrderId}|${razorpayPaymentId}`)
                .digest('hex');

              // Constant-time comparison
              let isValid = false;
              if (razorpaySignature.length === generatedSignature.length) {
                isValid = crypto.timingSafeEqual(
                  Buffer.from(generatedSignature, 'utf-8'),
                  Buffer.from(razorpaySignature, 'utf-8')
                );
              }

              if (!isValid) {
                res.writeHead(400, { 'Content-Type': 'application/json' });
                res.end(JSON.stringify({ success: false, error: 'Invalid Razorpay payment signature.' }));
                return;
              }

              res.writeHead(200, { 'Content-Type': 'application/json' });
              res.end(JSON.stringify({
                success: true,
                message: 'Razorpay test payment verified successfully.',
                reservationId,
                orderId: razorpayOrderId,
                paymentId: razorpayPaymentId
              }));
            } catch (err: any) {
              res.writeHead(500, { 'Content-Type': 'application/json' });
              res.end(JSON.stringify({ success: false, error: err.message }));
            }
          });
          return;
        }

        next();
      });
    }
  };
}

// https://vite.dev/config/
export default defineConfig({
  plugins: [react(), razorpayDevServerPlugin()],
  build: {
    rolldownOptions: {
      output: {
        manualChunks(id) {
          if (id.includes('node_modules/react') || id.includes('node_modules/react-dom')) {
            return 'react-vendor';
          }
          if (id.includes('node_modules/leaflet')) {
            return 'map-vendor';
          }
          if (id.includes('node_modules/@supabase')) {
            return 'supabase-vendor';
          }
          if (id.includes('node_modules/lucide-react') || id.includes('node_modules/canvas-confetti')) {
            return 'ui-vendor';
          }
        },
      },
    },
  },
});
