// Deterministic 5-pillar health-score engine.
//
// Invoked on every transaction write (wire this to a Database Webhook on the
// `transactions` table, or call it from the Mono-sync function) and on manual
// recalcs. It reads the user's financial data with the SERVICE ROLE (bypassing
// RLS), computes the five pillar scores + composite, and inserts one row into
// `health_scores`. Clients never compute this — they only read the history.
//
// SCORING IS A DOCUMENTED SKELETON. The five pillar definitions are fixed by
// the brief, but the exact sub-weights, thresholds, and the composite weighting
// are product decisions that need calibration with real Nigerian data. Every
// heuristic below is marked and centralised so tuning is a one-file change.
// See the README "open questions" note — this is the single biggest under-spec.

import { createClient } from "npm:@supabase/supabase-js@2.108.2";
import { handlePreflight, jsonResponse } from "../_shared/cors.ts";

type Pillar = "spend" | "save" | "borrow" | "earn" | "plan";

interface PillarResult {
  score: number; // 0–100
  reason: string; // plain-language "why", surfaced when the user taps the score
  inputs: Record<string, number>;
}

// PLACEHOLDER WEIGHTS — calibrate with product before launch.
const COMPOSITE_WEIGHTS: Record<Pillar, number> = {
  spend: 0.2,
  save: 0.25,
  borrow: 0.25,
  earn: 0.2,
  plan: 0.1,
};

const clamp = (n: number) => Math.max(0, Math.min(100, Math.round(n)));

Deno.serve(async (req) => {
  const preflight = handlePreflight(req);
  if (preflight) return preflight;

  try {
    const { profile_id, trigger = "transaction" } = await req.json();
    if (!profile_id) return jsonResponse({ error: "profile_id required" }, 400);

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    const data = await loadFinancials(supabase, profile_id);

    const pillars: Record<Pillar, PillarResult> = {
      spend: scoreSpend(data),
      save: scoreSave(data),
      borrow: scoreBorrow(data),
      earn: scoreEarn(data),
      plan: scorePlan(data),
    };

    const composite = clamp(
      (Object.keys(pillars) as Pillar[]).reduce(
        (sum, p) => sum + pillars[p].score * COMPOSITE_WEIGHTS[p],
        0,
      ),
    );

    const { error } = await supabase.from("health_scores").insert({
      profile_id,
      composite_score: composite,
      spend_score: pillars.spend.score,
      save_score: pillars.save.score,
      borrow_score: pillars.borrow.score,
      earn_score: pillars.earn.score,
      plan_score: pillars.plan.score,
      details: pillars,
      trigger,
    });
    if (error) throw error;

    return jsonResponse({ composite_score: composite, pillars });
  } catch (err) {
    console.error("calculate-health-score failed", err);
    return jsonResponse({ error: "scoring failed" }, 500);
  }
});

// ---------------------------------------------------------------------------
// Data loading — last 90 days, the window the dashboard trend uses.
// ---------------------------------------------------------------------------
interface Financials {
  income30d: number;
  expense30d: number;
  essentialExpense30d: number;
  discretionaryExpense30d: number;
  savingsBalance: number;
  activeLoanApr: number; // worst effective APR among recent calcs.
  loanRepayment30d: number;
  incomeStreams: number; // distinct income categories seen in 90d.
  activeGoals: number;
}

async function loadFinancials(
  // deno-lint-ignore no-explicit-any
  supabase: any,
  profileId: string,
): Promise<Financials> {
  // TODO: replace these placeholder aggregates with real SQL views / RPCs.
  // Kept as a stub so the scoring shape is reviewable before the queries land.
  void supabase;
  void profileId;
  return {
    income30d: 0,
    expense30d: 0,
    essentialExpense30d: 0,
    discretionaryExpense30d: 0,
    savingsBalance: 0,
    activeLoanApr: 0,
    loanRepayment30d: 0,
    incomeStreams: 0,
    activeGoals: 0,
  };
}

// ---------------------------------------------------------------------------
// Pillar heuristics (PLACEHOLDER thresholds — calibrate before launch).
// ---------------------------------------------------------------------------
function scoreSpend(d: Financials): PillarResult {
  const ratio = d.expense30d > 0 ? d.discretionaryExpense30d / d.expense30d : 0;
  const score = clamp(100 - ratio * 100); // less discretionary => higher.
  return {
    score,
    reason: `Discretionary spend is ${Math.round(ratio * 100)}% of your outflow.`,
    inputs: { discretionaryRatio: ratio },
  };
}

function scoreSave(d: Financials): PillarResult {
  const months = d.expense30d > 0 ? d.savingsBalance / d.expense30d : 0;
  const score = clamp((months / 6) * 100); // 6 months emergency fund = full.
  return {
    score,
    reason: `You have about ${months.toFixed(1)} months of expenses saved.`,
    inputs: { emergencyFundMonths: months },
  };
}

function scoreBorrow(d: Financials): PillarResult {
  // Effective APR dominates: predatory loan apps must visibly tank this pillar.
  const aprPenalty = Math.min(100, d.activeLoanApr / 3); // 300% APR => 100 penalty.
  const score = clamp(100 - aprPenalty);
  return {
    score,
    reason: d.activeLoanApr > 0
      ? `An active loan carries an effective APR of ${Math.round(d.activeLoanApr)}%.`
      : "No high-cost loans detected — good.",
    inputs: { effectiveApr: d.activeLoanApr },
  };
}

function scoreEarn(d: Financials): PillarResult {
  // Income diversity proxy: more streams => more stability.
  const diversity = Math.min(1, d.incomeStreams / 3);
  const score = clamp(40 + diversity * 60);
  return {
    score,
    reason: `Income comes from ${d.incomeStreams} stream(s).`,
    inputs: { incomeStreams: d.incomeStreams },
  };
}

function scorePlan(d: Financials): PillarResult {
  const score = clamp(d.activeGoals > 0 ? 70 : 30);
  return {
    score,
    reason: d.activeGoals > 0
      ? `You're tracking ${d.activeGoals} active goal(s).`
      : "No active goals yet — set one to start planning.",
    inputs: { activeGoals: d.activeGoals },
  };
}
