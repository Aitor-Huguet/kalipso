// kalipso.sh's Worker. The site is static files, but Cloudflare serves them whole, and Safari won't
// play a video that can't be fetched in byte ranges, so this answers ranges for the videos.

type Env = { ASSETS: { fetch(request: Request): Promise<Response> } };

export default {
  async fetch(request: Request, env: Env) {
    const response = await env.ASSETS.fetch(request);
    const range = /^bytes=(\d*)-(\d*)$/.exec(request.headers.get('range') ?? '');
    const headers = new Headers(response.headers);
    headers.set('accept-ranges', 'bytes');
    if (!range || response.status !== 200) return new Response(response.body, { status: response.status, headers });
    const body = await response.arrayBuffer();
    const size = body.byteLength;
    const start = range[1] ? Number(range[1]) : Math.max(0, size - Number(range[2]));
    const end = range[1] && range[2] ? Math.min(Number(range[2]), size - 1) : size - 1;
    if (start > end) return new Response(null, { status: 416, headers: { 'content-range': `bytes */${size}` } });
    headers.set('content-range', `bytes ${start}-${end}/${size}`);
    headers.delete('content-length');
    return new Response(body.slice(start, end + 1), { status: 206, headers });
  },
};
