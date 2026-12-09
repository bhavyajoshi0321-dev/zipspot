import type { ServerResponse } from 'http';
import { handleSignTestPayment, type ApiRequest } from './_handlers.ts';

export default async function handler(req: ApiRequest, res: ServerResponse) {
  await handleSignTestPayment(req, res);
}
