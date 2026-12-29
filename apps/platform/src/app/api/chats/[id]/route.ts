import { ChatError, decide, getThread } from "@/lib/chat-db";
import { jsonResponse, optionsResponse } from "@/lib/api-cors";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

type Ctx = { params: { id: string } };

export async function OPTIONS() {
  return optionsResponse();
}

export async function GET(_req: Request, { params }: Ctx) {
  const thread = await getThread(params.id);
  if (!thread) return jsonResponse({ error: "Chat not found" }, 404);
  return jsonResponse({ thread });
}

/** Doctor decision: { action: "accept" | "decline" | "close" } */
export async function PATCH(request: Request, { params }: Ctx) {
  try {
    const body = await request.json();
    const thread = await decide(params.id, body?.action);
    return jsonResponse({ thread });
  } catch (err) {
    if (err instanceof ChatError) {
      return jsonResponse({ error: err.message }, err.status);
    }
    return jsonResponse({ error: "Failed to update chat" }, 500);
  }
}
