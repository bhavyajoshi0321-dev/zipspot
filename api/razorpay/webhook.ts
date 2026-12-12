import type { ServerResponse } from 'http';
import { handleRazorpayWebhook, type ApiRequest } from './_handlers.ts';

export default async function handler(req: ApiRequest, res: ServerResponse) {
  await handleRazorpayWebhook(req, res);
}
