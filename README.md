# AI Access Hub

A pay-per-hour AI platform providing flexible, subscription-free access to premium generative AI models. Users purchase time-boxed sessions for chat, image generation, or video generation — paying only for the time and credits they actually consume.

> **Hackathon Submission Note:** Payment processing is simulated. Gemini 2.5 Flash is the only fully operational chat model. Image and video generation are wired to live Hugging Face and HunyuanVideo endpoints respectively.

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Environment Variables](#environment-variables)
- [Supabase Setup](#supabase-setup)
- [Pricing Model](#pricing-model)
- [Session Lifecycle](#session-lifecycle)
- [AI Models](#ai-models)
- [Roadmap](#roadmap)

---

## Overview

Most AI platforms enforce a monthly subscription regardless of usage. AI Access Hub inverts that model: users select a session type (chat, image, or video), choose a duration or credit pack, pay a flat rate in INR, and receive access that expires when the time or credits run out. No recurring billing, no forgotten charges.

The platform targets users who need premium AI access occasionally — for a writing sprint, a design session, or a one-off task — without committing to ongoing fees.

---

## Features

### Chat

- Streaming responses via Gemini 2.5 Flash (OpenAI-compatible API format)
- Multimodal input: plain text, images, PDFs, DOCX, and PPTX files
- PDF and DOCX content is extracted client-side and injected into the message — no server-side file storage
- Persistent conversation history scoped to each session
- Conversation sidebar listing all previous exchanges with timestamps
- Message navigation panel (Cmd/Ctrl+K): groups message pairs into numbered blocks, tracks active block on scroll, smooth-scrolls and highlights on selection
- Artifact rendering: AI responses containing fenced `artifact` blocks are parsed and rendered with syntax highlighting, copy-to-clipboard, per-type download, and fullscreen view
- Live session stats sidebar: time remaining, tokens used vs. limit, image and video credit balances
- Session renewal dialog: reactivates an expired session in-place, preserving all history

### Image Generation

- Stable Diffusion via Hugging Face Inference API
- Configurable parameters: prompt, negative prompt, steps (10–50), CFG scale (1–20), seed, output dimensions (256/512/768/1024 px), batch size (1–4)
- Generated images uploaded to Supabase Storage
- Generation history navigation (Cmd/Ctrl+K)
- Fullscreen image viewer with batch navigation

### Video Generation

- Text-to-video via `tencent/HunyuanVideo` on Hugging Face
- Configurable frame count and FPS
- Automatic retry on model cold-start (up to 3 attempts, 2-minute timeout)
- Video gallery with status filters: all, completed, processing, failed
- Download and in-browser playback with generation metadata

### Platform

- Email/password authentication via Supabase Auth (email verification bypassed by database trigger for frictionless demo access)
- Dark and light theme toggle, persisted via DOM class
- Fully responsive layout

---

## Architecture

```
Browser (React + Vite)
    |
    |-- Supabase Auth          (email/password sessions)
    |-- Supabase Database      (user_sessions, conversations, messages, image/video records)
    |-- Supabase Storage       (generated images, generated videos)
    |-- Supabase Edge Functions
            |-- /chat              (proxies to Lovable AI Gateway -> Gemini 2.5)
            |-- /generate-image    (proxies to Hugging Face Inference API -> Stable Diffusion)
            |-- /generate-video    (proxies to Hugging Face Inference API -> HunyuanVideo)
            |-- /sd-generate       (legacy Stable Diffusion endpoint)
```

All AI calls are made from Edge Functions, never from the browser directly. API keys are stored as Supabase secrets and never exposed to the client.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | React 18, TypeScript, Vite |
| Styling | Tailwind CSS, shadcn/ui, Radix UI |
| Backend | Supabase (PostgreSQL, Auth, Edge Functions, Storage) |
| Data fetching | TanStack Query v5 |
| Chat AI | Lovable AI Gateway (OpenAI-compatible, routes to Gemini 2.5) |
| Image AI | Hugging Face Inference API (Stable Diffusion 1.5 / SDXL / SD3) |
| Video AI | Hugging Face Inference API (tencent/HunyuanVideo) |
| File parsing | pdfjs-dist, mammoth (DOCX), client-side only |
| Package manager | Bun |

---

## Project Structure

```
src/
  pages/
    Index.tsx              # Marketing landing page
    Auth.tsx               # Sign in / Sign up
    Dashboard.tsx          # Active sessions + conversation history + plan purchase
    Chat.tsx               # AI chat interface
    ImageGen.tsx           # Stable Diffusion image generation
    VideoGen.tsx           # HunyuanVideo text-to-video
  components/
    chat-ui/               # Full chat system (ModernChatInterface + sub-components)
      components/          # ChatInput, ChatMessage, ChatSidebar, MessageNavigationPanel, etc.
      hooks/               # useAutoScroll, useKeyboardShortcuts, useMessageNavigation
      renderers/           # CodeBlock, MarkdownRenderer, FileArtifactCard
      providers/           # ThemeProvider
    artifacts/             # ArtifactContainer, renderers for code/markdown/image, fullscreen modal
    image-gen/             # ImageGenInterface, ImageGenInput, GenerationBlockCard, gallery
    chat/                  # ImageGenerator (inline quick-generate inside chat)
    ui/                    # shadcn/ui primitives
    PlanSelector.tsx       # Three-tab purchase flow (Chat / Image / Video)
    SessionTimer.tsx       # Live countdown with expiry toast
    SessionRenewalDialog.tsx
    PricingSection.tsx
    Hero.tsx, Features.tsx, Header.tsx, PricingCard.tsx
  hooks/
    use-toast.ts
    use-mobile.tsx
  lib/
    utils.ts
    artifactParser.ts
    documentExport.ts
  integrations/
    supabase/              # Generated client and type definitions
supabase/
  functions/               # Deno Edge Functions: chat, generate-image, generate-video, sd-generate
  migrations/              # PostgreSQL schema migrations
```

---

## Getting Started

### Prerequisites

- [Bun](https://bun.sh) >= 1.0 (or Node.js >= 18 with npm)
- A [Supabase](https://supabase.com) project
- A Lovable AI Gateway API key (for chat)
- A Hugging Face API key (for image and video generation)

### Local Development

```bash
# 1. Clone the repository
git clone <repository-url>
cd <repository-directory>

# 2. Install dependencies
bun install

# 3. Copy the environment template and fill in your values
cp .env.example .env

# 4. Start the development server
bun run dev
```

The app will be available at `http://localhost:5173`.

### Production Build

```bash
bun run build
bun run preview
```

---

## Environment Variables

Copy `.env.example` to `.env` and supply the following values:

| Variable | Description |
|---|---|
| `VITE_SUPABASE_URL` | Your Supabase project URL (`https://<id>.supabase.co`) |
| `VITE_SUPABASE_PUBLISHABLE_KEY` | Supabase anon/public key |
| `VITE_SUPABASE_PROJECT_ID` | Supabase project reference ID |

The following secrets must be set in Supabase (Dashboard > Settings > Edge Functions > Secrets), **not** in `.env`:

| Secret | Used by |
|---|---|
| `LOVABLE_API_KEY` | `chat` edge function |
| `HUGGINGFACE_API_KEY` | `generate-image`, `generate-video`, `sd-generate` edge functions |

---

## Supabase Setup

### Apply Migrations

```bash
# Using the Supabase CLI
supabase db push
```

Migrations are located in `supabase/migrations/` and cover:

- User session schema (`user_sessions`, `session_config`)
- Conversation and message storage
- Image generation records and Stable Diffusion session tracking
- Video generation records
- Email auto-confirmation trigger (bypasses email verification for demo)

### Deploy Edge Functions

```bash
supabase functions deploy chat
supabase functions deploy generate-image
supabase functions deploy generate-video
supabase functions deploy sd-generate
```

---

## Pricing Model

All prices are in Indian Rupees (INR). There are no recurring charges.

### Chat Sessions

| Plan | Model | 1 h | 2 h | 3 h | 4 h |
|---|---|---|---|---|---|
| Basic | Gemini 2.5 Flash Lite | 10 | 18 | 24 | 30 |
| Standard | Gemini 2.5 Flash | 25 | 45 | 60 | 75 |
| Pro | Gemini 2.5 Pro | 30 | 55 | 75 | 95 |

### Image Generation Sessions

| Plan | Model | 1 h | 2 h | 3 h | 4 h | Credits |
|---|---|---|---|---|---|---|
| SD Basic | Stable Diffusion 1.5 | 15 | 28 | 38 | 48 | 20 |
| SD Standard | Stable Diffusion XL | 30 | 55 | 75 | 90 | 40 |
| SD Pro | Stable Diffusion 3 | 50 | 90 | 125 | 150 | 80 |

### Video Generation Packs

| Pack | Videos | Price |
|---|---|---|
| Starter | 1 | 30 |
| Pro | 3 | 50 |
| Unlimited | 10 | 150 |

Video packs expire after 24 hours regardless of credits remaining.

---

## Session Lifecycle

1. **Purchase** — A row is inserted into `user_sessions` with `status = 'active'`, `expires_at`, and initial credit counts.
2. **Active use** — Each chat call checks `expires_at` and `tokens_used` server-side before invoking the AI. Image and video calls decrement their respective credit counters.
3. **Expiry warning** — A toast notification fires at 5 minutes remaining.
4. **Expiry** — The session row is updated to `status = 'expired'`. Subsequent calls are rejected.
5. **Renewal** — The `SessionRenewalDialog` issues an `UPDATE` on the existing row, resetting `status`, `expires_at`, `tokens_used`, and `images_generated`. Conversation history linked to the session ID is preserved.

Multiple concurrent active sessions per user are supported.

---

## AI Models

### Chat

Requests are sent to `https://ai.gateway.lovable.dev/v1/chat/completions` in OpenAI message format. The gateway routes to the appropriate Gemini model based on the `model` field.

Token limits per plan are stored in the `session_config` table and enforced by the edge function before every call.

### Image Generation

Routed to the Hugging Face Inference API. The model selected depends on the plan tier:

| Tier | Model ID |
|---|---|
| Basic | `runwayml/stable-diffusion-v1-5` |
| Standard | `stabilityai/stable-diffusion-xl-base-1.0` |
| Pro | `stabilityai/stable-diffusion-3-medium-diffusers` |

Generated images are stored in the `sd-generated-images` Supabase Storage bucket. The edge function handles 503 model-loading responses gracefully.

### Video Generation

Routed to `tencent/HunyuanVideo` via the Hugging Face Inference API. The edge function polls until completion, retries up to three times on cold-start failures, and uploads the resulting video to Supabase Storage.

---

## Roadmap

- Real payment integration (Razorpay / Stripe)
- Dual model collaboration view (split-screen, two models on the same prompt)
- Conversation context summary for long sessions
- Code project export as ZIP
- DOCX export of full conversation transcripts
- Usage analytics dashboard
- Additional chat models (GPT-4o, Claude Sonnet)
This project is built with:

- Vite
- TypeScript
- React
- shadcn-ui
- Tailwind CSS

