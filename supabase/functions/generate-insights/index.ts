// Natural-language insight generation (server-side Claude call).
//
// Turns a computed health score into 2–3 Nigeria-specific, naira/inflation-
// aware insights in Moneta's voice. This is the ONLY place the Anthropic API is
// called — never from the Flutter client. Used by both the guest diagnostic and
// the live score. The caller persists the returned insights (onto the
// diagnostic_sessions row, or the health_scores.details payload).
//
// Model: claude-opus-4-8 (default per house standard). Structured outputs
// guarantee a parseable shape; adaptive thinking improves the reasoning behind
// each insight. ANTHROPIC_API_KEY is an Edge Function secret, set with:
//   supabase secrets set ANTHROPIC_API_KEY=sk-ant-...

import Anthropic from "npm:@anthropic-ai/sdk@0.105.0";
import { handlePreflight, jsonResponse } from "../_shared/cors.ts";

interface InsightRequest {
  composite_score: number;
  pillars: { spend: number; save: number; borrow: number; earn: number; plan: number };
  context?: Record<string, unknown>; // optional extra facts (worst APR, top category…).
}

const SYSTEM_PROMPT = `You are Moneta, a financial-health companion for Nigerian \
adults. Voice: warm and encouraging, like a friend who's good with money. \
Direct, never condescending, never shame-based. Nigerian-aware but globally \
neutral — no slang. You reason in naira and account for naira inflation eroding \
savings. You understand irregular multi-stream income, predatory loan-app APRs, \
heavy cash use, and family financial obligations.

Given a 0–100 composite health score and its five pillar scores (Spend, Save, \
Borrow, Earn, Plan), write 2–3 short insights. Lead with the pillar dragging the \
score down most and say why in plain language. Each insight is specific and \
actionable. Do NOT give regulated investment advice or name guaranteed returns. \
Never invent numbers you were not given.`;

const OUTPUT_SCHEMA = {
  type: "object",
  properties: {
    insights: {
      type: "array",
      items: {
        type: "object",
        properties: {
          pillar: { type: "string", enum: ["spend", "save", "borrow", "earn", "plan"] },
          headline: { type: "string" },
          body: { type: "string" },
        },
        required: ["pillar", "headline", "body"],
        additionalProperties: false,
      },
    },
  },
  required: ["insights"],
  additionalProperties: false,
} as const;

Deno.serve(async (req) => {
  const preflight = handlePreflight(req);
  if (preflight) return preflight;

  try {
    const payload = (await req.json()) as InsightRequest;
    const client = new Anthropic({ apiKey: Deno.env.get("ANTHROPIC_API_KEY")! });

    const message = await client.messages.create({
      model: "claude-opus-4-8",
      max_tokens: 2000,
      thinking: { type: "adaptive" },
      system: SYSTEM_PROMPT,
      output_config: { format: { type: "json_schema", schema: OUTPUT_SCHEMA } },
      messages: [
        {
          role: "user",
          content: `Generate insights from this score:\n${JSON.stringify(payload)}`,
        },
      ],
    });

    const text = message.content.find((b) => b.type === "text");
    if (!text || text.type !== "text") throw new Error("no text block returned");

    return jsonResponse(JSON.parse(text.text));
  } catch (err) {
    console.error("generate-insights failed", err);
    return jsonResponse({ error: "insight generation failed" }, 500);
  }
});
