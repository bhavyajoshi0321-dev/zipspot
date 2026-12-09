import type { ServerResponse } from 'http';
import { handleVerifyPayment, type ApiRequest } from './_handlers.ts';

export default async function handler(req: ApiRequest, res: ServerResponse) {
  await handleVerifyPayment(req, res);
}
