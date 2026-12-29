import { ChatError, postMessage } from "@/lib/chat-db";
import { jsonResponse, optionsResponse } from "@/lib/api-cors";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function OPTIONS() {
  return optionsResponse();
}

/** { from: "patient" | "doctor", text } — rejected unless the doctor accepted the chat. */
export async function POST(
  request: Request,
  { params }: { params: { id: string } }
) {
  try {
    const body = await request.json();
    const thread = await postMessage(params.id, body?.from, body?.text);
    return jsonResponse({ thread }, 201);
  } catch (err) {
    if (err instanceof ChatError) {
      return jsonResponse({ error: err.message }, err.status);
    }
    return jsonResponse({ error: "Failed to send message" }, 500);
  }
}
