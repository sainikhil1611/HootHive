# HootHive

A Streamlit app for turning lecture/video recordings into searchable study
material using the [TwelveLabs](https://twelvelabs.io) video-AI API: upload
or link a video, then generate summaries, chapters, highlights, and
free-form analysis, or search across your videos with natural-language Q&A
and get back timestamped clips.

## Quick start (devcontainer — recommended)

1. Prereqs: [Docker](https://docs.docker.com/get-docker/), [VS Code](https://code.visualstudio.com/) + the "Dev Containers" extension.
2. Open this folder in VS Code → "Reopen in Container" when prompted.
3. `cp .env.example .env` and fill in values (see table below).
4. Run: `streamlit run app.py` → open http://localhost:8501

## Manual setup (no devcontainer)

```bash
git clone <this repo>
cd HootHive
python3 -m venv venv && source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env   # then fill in API_KEY and INDEX_ID
streamlit run app.py
```

Open http://localhost:8501. On startup, if `API_KEY`/`INDEX_ID` are missing
or invalid the app shows a clear "Configuration Error" message via
`st.error()` and stops — no stack trace.

TwelveLabs setup, if you don't have an account yet:
1. Create an account at the [TwelveLabs Playground](https://playground.twelvelabs.io/).
2. Create an index, selecting the Marengo 2.6 and Pegasus 1.1 models.
3. Get your API key from the [dashboard](https://playground.twelvelabs.io/dashboard/api-key).
4. Copy the index ID from the index's URL: `https://playground.twelvelabs.io/indexes/{index_id}`.

## Environment variables

| Variable | Required | Purpose | Where to get it |
|---|---|---|---|
| `API_KEY` | Yes (or `TWELVE_LABS_API_KEY`) | TwelveLabs API key | https://playground.twelvelabs.io/dashboard/api-key |
| `TWELVE_LABS_API_KEY` | Alternative to `API_KEY` | Same as above | Same as above |
| `INDEX_ID` | Yes | TwelveLabs index to upload/search within | Index URL in the TwelveLabs Playground |

## Testing

`test_analysis.py`, `test_config.py`, `test_corrected_search.py`, and
`test_search_api.py` are **manual smoke-test scripts, not an automated test
suite**. Each one makes live calls to the TwelveLabs API (listing videos,
searching, summarizing) using whatever `.env` credentials are present, and
prints ✅/❌ to stdout rather than asserting — they do not fail the process
on error, so they are not meaningful to run in CI. Run them individually,
with real credentials in `.env` and at least one video already uploaded to
your index:

```bash
python test_config.py            # sanity-checks API_KEY/INDEX_ID are set and valid
python test_search_api.py        # exercises the search endpoint with sample queries
python test_corrected_search.py  # exercises search + per-video filtering
python test_analysis.py          # exercises summary/chapters/highlights/open-analysis generation
```

Without credentials configured, each script prints a "missing credentials"
message and exits cleanly (verified: no exceptions escape, no traceback).

## Deployment

Build the production image: `docker build -t hoothive .`
Run it: `docker run --env-file .env -p 8501:8501 hoothive`
This container runs on any host (Fly.io, Render, a VPS with Docker) — see
[DEPLOYMENT.md](../DEPLOYMENT.md) in the Projects root for the full walkthrough.

## Known limitations

- All TwelveLabs-dependent behavior (upload, indexing, summary/chapter/
  highlight generation, search, Q&A) is **unverified without a live
  TwelveLabs API key and index** — this task validated install, compile,
  container startup, and the graceful missing-config UX, but not actual
  API responses.
- `yt_dlp` downloads arbitrary user-supplied video URLs, which means
  outbound network egress to third-party hosts from wherever this is
  deployed — worth considering for sandboxing/network policy.
- HLS snippet extraction (`create_analysis_video_snippet`) shells out to
  the system `ffmpeg` binary (installed in both the Dockerfile and the
  devcontainer for this reason); this code path is only exercised for
  TwelveLabs HLS streaming URLs and was not reachable/testable without
  live credentials.
- This README previously advertised a Discord bot ("HootBot"), flashcard/
  quiz builder, and PDF export as features. None of that exists in the
  current code (`app.py`/`utils.py`) — this rewrite documents only what is
  actually implemented.
