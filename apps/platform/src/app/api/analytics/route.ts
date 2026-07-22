import { buildAnalytics } from "@/lib/db";
import { jsonResponse, optionsResponse } from "@/lib/api-cors";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function OPTIONS() {
  return optionsResponse();
}

export async function GET() {
  const analytics = await buildAnalytics();
  return jsonResponse(analytics);
}
