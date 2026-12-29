import { ChatError, listThreads, requestChat } from "@/lib/chat-db";
import { jsonResponse, optionsResponse } from "@/lib/api-cors";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function OPTIONS() {
  return optionsResponse();
}

/** GET /api/chats?patientId=...&physician=... */
export async function GET(request: Request) {
  const { searchParams } = new URL(request.url);
  const threads = await listThreads({
    patientId: searchParams.get("patientId") ?? undefined,
    physician: searchParams.get("physician") ?? undefined,
  });
  return jsonResponse({ threads });
}

/** Patient asks for a chat. Creates a pending request the doctor must accept. */
export async function POST(request: Request) {
  try {
    const body = await request.json();
    const thread = await requestChat(body ?? {});
    return jsonResponse({ thread }, 201);
  } catch (err) {
    if (err instanceof ChatError) {
      return jsonResponse({ error: err.message }, err.status);
    }
    return jsonResponse({ error: "Failed to create chat request" }, 500);
  }
}
