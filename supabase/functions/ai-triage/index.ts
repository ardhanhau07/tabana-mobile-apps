// =============================================================================
// TABANA - SUPABASE EDGE FUNCTION: ai-triage (GEMINI API)
// Provides:
// 1. Ringkasan (Summarization & Actionable Operational Recommendation)
// 2. Deteksi Duplikat (Embedding via text-embedding-004 + Semantic LLM Verification)
// 3. Prioritas & Eskalasi (Priority Scoring: Rendah/Sedang/Tinggi/Kritis + Siaga 1-4)
// =============================================================================

import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.48.1";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

interface TriageRequest {
  report_id?: string;
  category: string;
  title: string;
  description: string;
  district: string;
  address_detail?: string;
  affected_count?: number;
  water_level_cm?: string;
  urgent_needs?: string[];
}

interface GeminiTriageResult {
  summary: string;
  recommended_action: string;
  priority: "Rendah" | "Sedang" | "Tinggi" | "Kritis";
  escalation: "Siaga 4" | "Siaga 3" | "Siaga 2" | "Siaga 1";
  priority_reason: string;
  reasoning_points: Array<{ label: string; detail: string }>;
  is_duplicate: boolean;
  duplicate_of_code: string | null;
  similarity_explanation: string | null;
  confidence_score: number;
}

serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const geminiApiKey = Deno.env.get("GEMINI_API_KEY");
    const supabaseUrl = Deno.env.get("https://xzimxwkgvjfwybregcvg.supabase.co");
    const supabaseServiceRoleKey = Deno.env.get("sb_publishable_mJvLJjfCpGpou4DD34JwBA_ODsYyQUJ");

    if (!geminiApiKey) {
      throw new Error("Missing GEMINI_API_KEY environment variable");
    }

    const supabase = createClient(
      supabaseUrl ?? "",
      supabaseServiceRoleKey ?? ""
    );

    const payload: TriageRequest = await req.json();
    const fullText = `[${payload.category}] ${payload.title}. Lokasi: ${payload.district} (${payload.address_detail ?? "-"}). Dampak: ${payload.affected_count ?? 0} warga terdampak, tinggi air: ${payload.water_level_cm ?? "-"}. Kronologi: ${payload.description}`;

    // -------------------------------------------------------------------------
    // STEP 1: Compute Text Embedding via Gemini text-embedding-004 (768 dims)
    // -------------------------------------------------------------------------
    let embedding: number[] | null = null;
    let candidateDuplicates: Array<{
      id: string;
      code: string;
      title: string;
      description: string;
      district: string;
      similarity: number;
    }> = [];

    const embedRes = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/text-embedding-004:embedContent?key=${geminiApiKey}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          model: "models/text-embedding-004",
          content: { parts: [{ text: fullText }] },
        }),
      }
    );

    if (embedRes.ok) {
      const embedJson = await embedRes.json();
      embedding = embedJson?.embedding?.values ?? null;
    }

    // -------------------------------------------------------------------------
    // STEP 2: Query pgvector for Candidate Duplicate Reports in Supabase
    // -------------------------------------------------------------------------
    if (embedding && supabaseUrl && supabaseServiceRoleKey) {
      const { data: matches } = await supabase.rpc("match_duplicate_reports", {
        query_embedding: embedding,
        match_threshold: 0.78,
        match_count: 3,
        exclude_report_id: payload.report_id ?? "00000000-0000-0000-0000-000000000000",
        filter_category: payload.category,
      });

      if (matches && Array.isArray(matches)) {
        candidateDuplicates = matches;
      }
    }

    // -------------------------------------------------------------------------
    // STEP 3: Call Gemini 2.5 Flash for Summarization, Duplicate Check & Priority
    // -------------------------------------------------------------------------
    const systemPrompt = `Anda adalah Sistem AI Triage Operasional Tabana untuk Pusat Pengendalian Operasi (Pusdalops) BNPB & PKD di Indonesia.
Tugas Anda menganalisis laporan bencana masuk dan menghasilkan JSON terstruktur dengan 3 fungsi utama:
1. RINGKASAN & TINDAKAN (summary & recommended_action): Ringkas situasi secara lugas, tenang, dan operasional dalam Bahasa Indonesia, serta berikan rekomendasi tindakan taktis (contoh: "Kirim tim evakuasi perahu karet ke Dayeuhkolot RW 04").
2. DETEKSI DUPLIKAT (is_duplicate, duplicate_of_code, similarity_explanation): Bandingkan laporan ini dengan daftar kandidat laporan serupa. Jika melaporkan kejadian, lokasi, dan waktu yang sama, tandai is_duplicate = true beserta kode laporan induknya.
3. PENENTUAN PRIORITAS & ESKALASI (priority, escalation, priority_reason, reasoning_points):
   - "Kritis" (Siaga 1): Ancaman jiwa langsung, warga terjebak, air > 80 cm, korban jiwa/luka berat, atau > 50 warga terdampak.
   - "Tinggi" (Siaga 2): Kerusakan infrastruktur signifikan, air 40-80 cm, butuh evakuasi kelompok rentan.
   - "Sedang" (Siaga 3): Genangan lokal / gangguan akses tanpa ancaman jiwa langsung.
   - "Rendah" (Siaga 4): Laporan informatif / peringatan dini skala kecil.`;

    const userPrompt = `LAPORAN MASUK:
- Kategori: ${payload.category}
- Judul: ${payload.title}
- Lokasi Kecamatan: ${payload.district}
- Detail Alamat: ${payload.address_detail ?? "-"}
- Jumlah Warga Terdampak: ${payload.affected_count ?? 0} jiwa
- Tinggi Genangan Air: ${payload.water_level_cm ?? "-"}
- Kebutuhan Mendesak: ${(payload.urgent_needs ?? []).join(", ") || "-"}
- Deskripsi Lapangan: ${payload.description}

KANDIDAT LAPORAN SERUPA DI DATABASE (PGVECTOR):
${
  candidateDuplicates.length === 0
    ? "Tidak ada kandidat laporan serupa."
    : candidateDuplicates
        .map(
          (c, i) =>
            `${i + 1}. Kode: ${c.code} | Kemiripan Vektor: ${(c.similarity * 100).toFixed(1)}% | Judul: ${c.title} | Lokasi: ${c.district} | Deskripsi: ${c.description}`
        )
        .join("\n")
}`;

    const geminiRes = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${geminiApiKey}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          systemInstruction: { parts: [{ text: systemPrompt }] },
          contents: [{ role: "user", parts: [{ text: userPrompt }] }],
          generationConfig: {
            temperature: 0.1,
            responseMimeType: "application/json",
            responseSchema: {
              type: "OBJECT",
              properties: {
                summary: { type: "STRING" },
                recommended_action: { type: "STRING" },
                priority: {
                  type: "STRING",
                  enum: ["Rendah", "Sedang", "Tinggi", "Kritis"],
                },
                escalation: {
                  type: "STRING",
                  enum: ["Siaga 4", "Siaga 3", "Siaga 2", "Siaga 1"],
                },
                priority_reason: { type: "STRING" },
                reasoning_points: {
                  type: "ARRAY",
                  items: {
                    type: "OBJECT",
                    properties: {
                      label: { type: "STRING" },
                      detail: { type: "STRING" },
                    },
                    required: ["label", "detail"],
                  },
                },
                is_duplicate: { type: "BOOLEAN" },
                duplicate_of_code: { type: "STRING", nullable: true },
                similarity_explanation: { type: "STRING", nullable: true },
                confidence_score: { type: "NUMBER" },
              },
              required: [
                "summary",
                "recommended_action",
                "priority",
                "escalation",
                "priority_reason",
                "reasoning_points",
                "is_duplicate",
                "confidence_score",
              ],
            },
          },
        }),
      }
    );

    if (!geminiRes.ok) {
      const errText = await geminiRes.text();
      throw new Error(`Gemini API Error (${geminiRes.status}): ${errText}`);
    }

    const geminiData = await geminiRes.json();
    const rawJsonText =
      geminiData?.candidates?.[0]?.content?.parts?.[0]?.text ?? "{}";
    const result: GeminiTriageResult = JSON.parse(rawJsonText);

    // -------------------------------------------------------------------------
    // STEP 4: Persist Triage Results & AI Recommendation Back to Supabase
    // -------------------------------------------------------------------------
    if (payload.report_id && supabaseUrl && supabaseServiceRoleKey) {
      const matchedParent = candidateDuplicates.find(
        (c) => c.code === result.duplicate_of_code
      );

      await supabase
        .from("reports")
        .update({
          ai_summary: result.summary,
          ai_recommended_action: result.recommended_action,
          ai_priority_suggestion: result.priority,
          ai_priority_reason: result.priority_reason,
          ai_confidence: result.confidence_score,
          status: result.is_duplicate
            ? "Terindikasi Duplikat"
            : "Menunggu Tinjauan",
          duplicate_of_id: matchedParent?.id ?? null,
          similarity_score: matchedParent?.similarity ?? null,
          embedding: embedding,
          ai_processed_at: new Date().toISOString(),
        })
        .eq("id", payload.report_id);

      await supabase.from("ai_recommendations").insert({
        report_id: payload.report_id,
        incident_code: "KJ-0412",
        region: payload.district,
        recommended_action: result.recommended_action,
        current_priority: "Tinggi",
        recommended_priority: result.priority,
        recommended_escalation: result.escalation,
        verified_reports_count: 8,
        duplicate_reports_count: candidateDuplicates.length,
        reasoning_points: result.reasoning_points,
        confidence_score: result.confidence_score,
        status: "Menunggu Keputusan",
      });
    }

    return new Response(
      JSON.stringify({
        success: true,
        triage: result,
        candidate_duplicates: candidateDuplicates,
      }),
      {
        headers: { ...corsHeaders, "Content-Type": "application/json" },
        status: 200,
      }
    );
  } catch (error) {
    const message = error instanceof Error ? error.message : String(error);
    return new Response(JSON.stringify({ success: false, error: message }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
      status: 500,
    });
  }
});
