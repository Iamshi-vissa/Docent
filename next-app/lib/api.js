export const API_URL = (process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000").replace(/\/$/, "");

// fetch() only throws when the request never got a response (server down,
// wrong port, CORS). The browser's message for that is just "Failed to fetch",
// so swap it for something that says what to check.
export async function apiFetch(path, options) {
  let res;
  try {
    res = await fetch(`${API_URL}${path}`, options);
  } catch {
    throw new Error(
      `Can't reach the Docent API at ${API_URL}. Make sure it's running: uvicorn api:app --port 8000`
    );
  }

  if (!res.ok) {
    let detail = `Request failed (${res.status})`;
    try {
      const body = await res.json();
      if (body?.detail) detail = typeof body.detail === "string" ? body.detail : JSON.stringify(body.detail);
    } catch {
      // not JSON, keep the status message
    }
    throw new Error(detail);
  }

  return res.json();
}
