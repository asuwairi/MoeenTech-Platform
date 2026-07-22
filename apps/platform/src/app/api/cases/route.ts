import { createCase, listCases, type IncomingCase } from "@/lib/db";
import { jsonResponse, optionsResponse } from "@/lib/api-cors";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function OPTIONS() {
  return optionsResponse();
}

export async function GET() {
  const cases = await listCases();
  return jsonResponse({ cases });
}

export async function POST(request: Request) {
  try {
    const body = (await request.json()) as IncomingCase;
    if (!body?.patientName?.trim()) {
      return jsonResponse({ error: "patientName is required" }, 400);
    }
    const created = await createCase(body);
    return jsonResponse({ case: created }, 201);
  } catch (err) {
    const message = err instanceof Error ? err.message : "Failed to save case";
    return jsonResponse({ error: message }, 500);
  }
}
