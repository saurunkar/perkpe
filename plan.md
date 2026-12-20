# PerkPe (Sentinel Finance OS) — `v2.0` Next-Version Architecture & Execution Plan

> [!IMPORTANT]
> **Baseline Audited:** Repository `https://github.com/saurunkar/perkpe` (`main` @ `92dc5c7`). This document captures the complete technical, security, AI, and product audit of `v1.0` alongside the Concrete Execution Plan for **`PerkPe v2.0`**.

---

## 1. Current Baseline Audit (`v1.0` State & Identified Gaps)

### 1.1 What Works in `v1.0`
- **First-Run Setup Wizard (`src/api/setup_routes.py` + `src/api/static/`):** End-to-end UI flow scanning Gmail via IMAP, detecting held credit cards (`src/mcp/card_detector.py`), saving cards to `aiosqlite` (`src/data/local_db.py`), and running background web benefit enrichment.
- **Multi-Card Product Deal Comparison (`src/mcp/product_search.py` + `src/api/product_routes.py`):** Queries live e-commerce base prices (`Amazon.in`, `Flipkart`, `Croma`, `Reliance Digital`, `Vijay Sales`), applies card cashback + scraped promo offers concurrently, and ranks cards by lowest Net Effective Price / highest **Effective Realized Value (ERV)**.
- **Arbitrator & Specialist Agents (`src/agents/arbitrator.py`, `specialist_*.py`):** Concurrent `asyncio.gather` ERV bidding across Lifestyle, Travel, and Utility specialists.
- **Buildathon Submission Assets:** Automated PowerPoint/PDF generator (`create_deck.ps1`) and pitch decks (`PerkPe_Idea_Submission_Deck.pptx`, `PerkPe_Idea_Submission_Deck.pdf`, `PerkPe.pdf`, `PerkPe_deck.pdf`).

### 1.2 Critical Technical, Security & Cloud Gaps Requiring `v2.0` Resolution

| # | Area | Exact Gap Found in `v1.0` Audit | `v2.0` Target Fix |
| :- | :--- | :--- | :--- |
| **1** | **Unimplemented `0`-Byte Core Modules** | `src/core/auth.py` (`0 B`), `src/core/adk_controller.py` (`0 B`), `src/data/vector_store.py` (`0 B`), and `tests/test_vector_matching.py` (`0 B`) are empty placeholder files. | Implement all 4 modules with strict Pydantic v2 contracts and unit/integration test coverage. |
| **2** | **Plaintext Global Credential State & Missing Auth** | `src/api/v1_routes.py` stores `gmail_email` and `gmail_password` in an unauthenticated process-global dict `_user_settings` (multi-user collision & memory exposure risk), and `DELETE /api/setup/reset` wipes tables without auth. | Implement per-user Google OAuth2 (`gmail.readonly` PKCE, zero raw App Passwords stored) + `HttpOnly; SameSite=Strict` session/JWT auth + encrypted token storage per `user_id`. |
| **3** | **Static Catch-All Path Handling & Missing `/healthz`** | `src/api/server.py` joins `{path:path}` directly (`os.path.join(static_dir, path)`) without canonical `Path.resolve().is_relative_to(static_dir)` confinement, and lacks a `/healthz` readiness probe. | Enforce strict path-traversal confinement, restricted CORS, CSRF validation, and a structured `/healthz` endpoint. |
| **4** | **Retired Gemini Model & Dummy `0.0` Embeddings** | `src/core/vertex_init.py` hardcodes retired `gemini-1.5-flash-001`, while `src/agents/arbitrator.py` passes `dummy_embedding = [0.0] * 768` and falls back to hard-muting `["travel"]` whenever AlloyDB isn't running locally. | Upgrade to `google-genai` (`gemini-2.5-flash` / `gemini-2.5-pro`) with Search Grounding + real `text-embedding-004` (`768-D`) vectors and a local SQLite/NumPy vector store fallback. |
| **5** | **Simplified Flat-% Cashback Math** | `src/mcp/card_detector.py` & `product_search.py` collapse all HDFC cards to `HDFC Millennia (5%)` / ICICI to `ICICI Coral (2%)` without per-cycle rupee caps, merchant exclusions, SmartBuy/GyFTR `3x–10x` multipliers, or EMI fee/GST drag. | Build a deterministic **Indian Card Rules & Cap Engine** modeling exact variant tiers, monthly rupee caps, voucher multipliers, milestone waivers, and RuPay-on-UPI rewards. |
| **6** | **Cloud Run `asia-south1` & WIF Standards (`AGENTS.md`)** | `config.py`, `deploy.sh`, and `service.yaml` hardcode `gdgpune-455206` (`us-central1`), `:latest` mutable tags, legacy Serverless VPC Connector checks, `print()` stdout logs, and no W3C OpenTelemetry trace propagation. | Standardize on `asia-south1` (Mumbai), **Workload Identity Federation (WIF — zero JSON keys)**, Artifact Registry `@sha256:...` digests, Secret Manager bindings, structured JSON logs with secret scrubbing, and OTel `traceparent` propagation. |
| **7** | **Local Dev Environment & Stale Docs** | No local `.venv` bootstrap script exists yet, `.coverage` was tracked in Git, and `README.md` still documents legacy `gmail_credentials.json` Desktop OAuth instead of the current wizard & `uv` workflow. | Provide 1-command `uv` `.venv` setup, `.env.example`, pre-push secret scanner, and updated local + Cloud Run runbooks. |

---

## 2. `PerkPe v2.0` Target Architecture

```mermaid
flowchart TD
    UI["Web PWA & Checkout Extension (Authenticated Session + CSRF)"] --> API["FastAPI Gateway (/healthz, OTel traceparent, Rate Limiter)"]
    API --> Auth["src/core/auth.py (Google Sign-In + Scoped Session + Encrypted Vault)"]
    API --> ADK["src/core/adk_controller.py (Gemini 2.5 Flash/Pro + Pydantic Schemas)"]
    ADK --> Arb["ArbitratorAgent (Real 768-D text-embedding-004 Intent Pruning)"]
    Arb --> Vec["src/data/vector_store.py (Local SQLite/NumPy Cosine <-> AlloyDB pgvector)"]
    Arb --> S1["Travel Specialist (Flights/Hotels/Lounge/Forex)"]
    Arb --> S2["Lifestyle & Dining Specialist (Swiggy/Zomato/BookMyShow)"]
    Arb --> S3["Utility & UPI Specialist (BBPS/Airtel/RuPay-on-UPI)"]
    Arb --> S4["Shopping & EMI Arbitrage Engine (Caps + SmartBuy + No-Cost EMI GST Math)"]
    S1 & S2 & S3 & S4 --> Rules["Indian Card Rules Catalog (50+ Exact Card Variants, Monthly Caps & Milestones)"]
    API --> Gmail["Privacy-Scoped Card & Statement Parser (Gmail OAuth2 Read-Only / Redacted IMAP)"]
```

---

## 3. Phased Implementation Plan (`v2.0` Workstreams)

### Phase 1 — Security, Auth & Multi-User State Isolation
1. **Implement `src/core/auth.py`:**
   - Google Sign-In (`ID Token` verification) + lightweight local operator PIN/passkey mode for single-user local runs.
   - Issue `HttpOnly; SameSite=Strict` signed session cookies + `X-CSRF-Token` validation on all state-mutating routes (`/api/setup/*`, `/api/v1/settings`, `/api/v1/intent`).
   - Encrypt sensitive per-user tokens at rest (`cryptography.fernet` keyed via Secret Manager / local `.env` `PERKPE_MASTER_KEY`); eliminate the global plaintext `_user_settings["gmail_password"]` dictionary in `src/api/v1_routes.py`.
2. **Harden `src/api/server.py` & Observability:**
   - Fix catch-all static file serving using `Path(static_dir).resolve()` containment check so `..` traversal is impossible.
   - Add `GET /healthz` returning service status, DB readiness, and version metadata.
   - Add structured JSON stdout logger with automatic secret redaction (`password`, `token`, `api_key`, `authorization`) and W3C `traceparent` middleware.
   - Add per-user / per-IP sliding-window rate limiting on `/api/setup/scan_gmail`, `/api/product/search`, and `/api/v1/trigger_auction`.

### Phase 2 — `google-genai` (`Gemini 2.5`), ADK Controller & Real Vector Store
1. **Upgrade `src/core/vertex_init.py` & Implement `src/core/adk_controller.py`:**
   - Migrate from deprecated `vertexai.generative_models` (`gemini-1.5-flash-001`) to the unified `google-genai` SDK supporting both `GEMINI_API_KEY` (local dev) and keyless GCP Workload Identity / Vertex AI (`asia-south1`).
   - Enforce strict Pydantic v2 response schemas (`ConfigDict(extra="forbid")`) for email extraction, merchant offer parsing, and Arbitrator Winning Move generation.
2. **Implement `src/data/vector_store.py` & `tests/test_vector_matching.py`:**
   - Generate real `768-D` embeddings via `text-embedding-004` (with deterministic local hash/TF-IDF fallback when offline).
   - Dual backend: **Local SQLite + NumPy cosine distance** (`1 - cos_sim < 0.2`) out-of-the-box locally, switching seamlessly to **AlloyDB `pgvector` (`<=>`)** when `ALLOYDB_HOST` is configured.
   - Remove the hardcoded `return ["travel"]` error fallback in `src/agents/arbitrator.py` so Travel deals are only pruned when the user actually expresses negative travel intent.

### Phase 3 — Exact Indian Credit Card ERV, Cap & Milestone Math Engine
1. **Expand `src/mcp/card_detector.py` into a `50+` Exact Indian Card Catalog:**
   - Distinguish exact card variants instead of collapsing by bank (`HDFC Infinia`, `HDFC Diners Black`, `HDFC Regalia Gold`, `HDFC Millennia`, `HDFC Swiggy`, `SBI Cashback`, `ICICI Amazon Pay`, `ICICI Emeralde`, `Axis Atlas`, `Axis Airtel`, `Axis Flipkart`, `Amex Platinum Travel`, `Amex MRCC`, `AU Ixigo`, `IDFC First Wealth`, `Tata Neu Infinity RuPay`).
2. **Upgrade `src/mcp/product_search.py` to True Net ERV Accounting:**
   - **Monthly / Statement Cap Enforcement:** Cap cashback at the card's actual per-cycle limit (e.g., `5%` up to `₹5,000` on SBI Cashback; `5%` up to `₹1,000` on HDFC Millennia) rather than assuming uncapped `5%` on a `₹1,50,000` MacBook.
   - **Reward Portal & Voucher Multipliers:** Factor `HDFC SmartBuy`, `Axis GrabDeals`, and `Amex Reward Multiplier` accelerated points (`3x–10x`) with point-to-rupee/airmile conversion values.
   - **No-Cost EMI vs. Instant Discount Calculator:** Subtract bank EMI processing fee (`₹199–₹299`) + **`18%` GST on interest component** so shoppers see whether "No-Cost EMI" actually beats upfront payment.
   - **Spend Milestone & Fee-Waiver Tracker:** Boost ERV when a purchase crosses a quarterly/annual milestone or annual-fee waiver threshold.

### Phase 4 — Cloud Run (`asia-south1`) WIF Deployment & Omnichannel UX
1. **Workspace Engineering Standards (`AGENTS.md`) Compliance:**
   - Multi-stage non-root `Dockerfile` (`UID 10001`, `/healthz` `HEALTHCHECK`, structured JSON stdout logs).
   - Replace `deploy.sh` & `service.yaml` `:latest` tags with keyless **GitHub Actions Workload Identity Federation (WIF)** + immutable Artifact Registry `@sha256:...` digest deployments in **`asia-south1` (Mumbai)** with Direct VPC Egress and Secret Manager bindings.
   - Add `scripts/check_secrets.py` pre-commit / CI secret scanner.
2. **User Experience & Omnichannel Surfaces:**
   - **07:00 AM IST Financial Winning Move Digest:** Scheduled Cloud Scheduler OIDC trigger evaluating expiring points, upcoming bill due dates, and subscription renewals.
   - **Browser Checkout Companion (Extension / Mobile Share-Sheet PWA):** Paste or auto-detect any Amazon/Flipkart product URL to get instant 1-card checkout guidance + missed-savings tracker.

---

## 4. Verification & Definition of Done for `v2.0`

- [ ] Local `uv venv .venv` + `pytest` suite passes **`100%`** (`0` `0`-byte stub files remaining; unit + integration tests covering Auth, Vector Store cosine pruning, Indian Card Cap/EMI math, Gmail parser, and API routes).
- [ ] Zero plaintext passwords in memory or SQLite; all LLM/API payloads validated with strict Pydantic v2 schemas and OpenTelemetry `traceparent` headers.
- [ ] Pre-push secret scanner passes with **`0` findings**.
- [ ] `Dockerfile` builds cleanly as non-root with `/healthz` returning `200 OK`, ready for `@sha256` digest-pinned Cloud Run deployment in `asia-south1`.
