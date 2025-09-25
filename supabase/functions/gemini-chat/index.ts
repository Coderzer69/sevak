// Supabase Edge Function: gemini-chat
// Receives chat messages, calls Google Gemini, returns assistant reply.

// Declare Deno global for TypeScript
declare const Deno: {
  env: {
    get(key: string): string | undefined;
  };
  serve(handler: (req: Request) => Response | Promise<Response>): void;
};

const GEMINI_API_KEY: string = Deno.env.get("GEMINI_API_KEY") ?? "";
const GEMINI_MODEL: string = Deno.env.get("GEMINI_MODEL") ?? "gemini-1.5-flash"; // you can set GEMINI_MODEL in Secrets (optional)

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "Content-Type": "application/json",
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "POST,OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type, Authorization",
    },
  });
}

type ChatMessage = { role: "user" | "assistant" | "system"; content: string };

async function callGemini(messages: ChatMessage[]): Promise<string> {
  if (!GEMINI_API_KEY) {
    throw new Error("Missing GEMINI_API_KEY secret");
  }

  // Map to Gemini's content schema
  const contents = messages.map((m) => ({
    role: m.role === "assistant" ? "model" : "user",
    parts: [{ text: m.content }],
  }));

  const endpoint =
    `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(GEMINI_MODEL)}:generateContent?key=${encodeURIComponent(GEMINI_API_KEY)}`;

  const res = await fetch(endpoint, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ contents }),
  });

  if (!res.ok) {
    const txt = await res.text();
    throw new Error(`Gemini error ${res.status}: ${txt}`);
  }

  const data = await res.json();
  const reply = (data?.candidates?.[0]?.content?.parts || [])
    .map((p: { text?: string }) => p?.text ?? "")
    .join("") || "Sorry, I couldn't generate a response right now.";
  return reply;
}

Deno.serve(async (req) => {
  // CORS preflight
  if (req.method === "OPTIONS") {
    return new Response(null, {
      headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Methods": "POST,OPTIONS",
        "Access-Control-Allow-Headers": "Content-Type, Authorization",
      },
    });
  }

  try {
    if (req.method !== "POST") {
      return jsonResponse({ error: "Method not allowed" }, 405);
    }

    const body = await req.json().catch(() => ({}));
    const messages: ChatMessage[] = Array.isArray(body?.messages)
      ? body.messages
      : [];

    if (messages.length === 0) {
      return jsonResponse({ error: "Missing 'messages' array" }, 400);
    }

    const reply = await callGemini(messages);
    return jsonResponse({ reply });
  } catch (e) {
    console.error(e);
    return jsonResponse({ error: String(e?.message || e) }, 500);
  }
});


