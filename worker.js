/**
 * Cloudflare Worker (free plan) hosting the new-api web console.
 *
 * Free plan cannot run the Go gateway (Cloudflare Containers is paid-only),
 * so this Worker:
 *   1. serves the static web console (web/dist, bound as ASSETS), and
 *   2. proxies gateway API paths to your own running new-api backend.
 *      The backend base URL MUST be configured as the GATEWAY_URL variable
 *      (Workers → text24 → Settings → Variables → GATEWAY_URL), e.g. the URL
 *      of your own backend (a Cloudflare Tunnel URL, or https://your-server:3000).
 *
 * When GATEWAY_URL is not set, /api and /v1 return a 503 telling you to set it.
 * There is no built-in fallback to any third-party gateway.
 *
 * The browser only ever talks to this same-origin Worker, so there are no
 * CORS problems; the proxy hop to the backend is server-side.
 */

const API_PREFIXES = [
  '/api',
  '/v1',
  '/midjourney',
  '/suno',
  '/mj',
  '/gemini',
  '/tts',
  '/openai',
  '/audio',
  '/gpt',
];

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (API_PREFIXES.some((p) => url.pathname.startsWith(p))) {
      const gateway = env.GATEWAY_URL;
      if (!gateway) {
        return new Response(
          JSON.stringify({
            success: false,
            message:
              'GATEWAY_URL is not configured. Set it in Cloudflare: Workers → text24 → Settings → Variables → GATEWAY_URL to the base URL of YOUR OWN running new-api backend (e.g. your Cloudflare Tunnel URL or https://your-server:3000).',
          }),
          { status: 503, headers: { 'Content-Type': 'application/json' } }
        );
      }

      const target = new URL(url.pathname + url.search, gateway);
      const headers = new Headers(request.headers);
      headers.set('X-Forwarded-Proto', 'https');
      headers.set('X-Forwarded-Host', url.host);

      const body =
        request.method === 'GET' || request.method === 'HEAD'
          ? undefined
          : await request.arrayBuffer();

      const resp = await fetch(target, {
        method: request.method,
        headers,
        body,
        redirect: 'follow',
      });

      // Present the backend as one same-origin API: strip its CORS headers.
      const out = new Headers(resp.headers);
      out.delete('access-control-allow-origin');
      out.delete('access-control-allow-credentials');
      out.delete('x-powered-by');
      return new Response(resp.body, {
        status: resp.status,
        statusText: resp.statusText,
        headers: out,
      });
    }

    // Static console (web/dist).
    if (!env.ASSETS) {
      return new Response(
        'Static assets binding (ASSETS) is missing. Check wrangler.jsonc "assets" section and redeploy.',
        { status: 500, headers: { 'Content-Type': 'text/plain' } }
      );
    }
    return env.ASSETS.fetch(request);
  },
};
