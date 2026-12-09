import react from '@vitejs/plugin-react';
import { defineConfig } from 'vite';
import type { Plugin } from 'vite';
import {
  handleCreateOrder,
  handleSignTestPayment,
  handleVerifyPayment,
} from './api/razorpay/_handlers.ts';

function razorpayDevServerPlugin(): Plugin {
  return {
    name: 'razorpay-dev-server',
    configureServer(server) {
      server.middlewares.use(async (req, res, next) => {
        if (req.url === '/api/razorpay/create-order') {
          await handleCreateOrder(req, res);
          return;
        }
        if (req.url === '/api/razorpay/sign-test-payment') {
          await handleSignTestPayment(req, res);
          return;
        }
        if (req.url === '/api/razorpay/verify-payment') {
          await handleVerifyPayment(req, res);
          return;
        }
        next();
      });
    },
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
