import type { ServerResponse } from 'http';
import { handleCreateOrder, type ApiRequest } from './_handlers.ts';

export default async function handler(req: ApiRequest, res: ServerResponse) {
  await handleCreateOrder(req, res);
}
