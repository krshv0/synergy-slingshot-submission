## Context for Lovable: All Changes Since Stable Diffusion Image Generation Implementation

The project has been migrated from the original Lovable-managed Supabase project to a new self-hosted Supabase project. Below is everything that has changed. Please sync to the latest `main` branch and read `CHANGELOG.md` in the repo root for full details.

---

### 1. New Supabase Project
- **Project ID**: `zaxowtufvxvijyejggsl`
- **URL**: `https://zaxowtufvxvijyejggsl.supabase.co`
- `supabase/config.toml` now contains `project_id = "zaxowtufvxvijyejggsl"`
- `.env` has been updated with new `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY`, and `VITE_SUPABASE_PROJECT_ID`

### 2. Stable Diffusion Image Generation Feature (New)
We added a complete Stable Diffusion image generation feature with the following files:

**Frontend:**
- `src/pages/ImageGen.tsx` — Dedicated page for image generation sessions. Mirrors `Chat.tsx` architecture. Has session timer, stats sidebar, auth checks, and credit tracking.
- `src/components/image-gen/ImageGenInterface.tsx` — Main generation UI. Calls `supabase.functions.invoke('sd-generate', { body: { params, sessionId, imageSessionId } })` to generate images. Handles credits, error states, model loading delays, batch generation.
- `src/components/image-gen/ImageGenInput.tsx` — Input form with prompt, negative prompt, steps, CFG scale, dimensions, batch count controls.
- `src/components/image-gen/GenerationBlockCard.tsx` — Card displaying a group of generated images with metadata.
- `src/components/image-gen/ImageFullscreenModal.tsx` — Fullscreen image viewer with navigation.
- `src/components/image-gen/ImageGenNavigation.tsx` — Side panel to browse generation history (Cmd+K shortcut).
- `src/components/image-gen/ImageGenWelcome.tsx` — Welcome screen with sample prompts.
- `src/components/image-gen/types.ts` — TypeScript types for GenerationParams, GeneratedImage, ImageGeneration, GenerationBlock.
- `src/components/image-gen/index.ts` — Barrel export.

**Routing:**
- `src/App.tsx` — Added `<Route path="/image-gen" element={<ImageGen />} />`.

**Dashboard:**
- `src/pages/Dashboard.tsx` — Updated to support image generation sessions. Sessions with `session_type: 'image_generation'` navigate to `/image-gen` instead of `/chat`.
- `src/components/PlanSelector.tsx` — Added Stable Diffusion plan options (`sd-basic`, `sd-standard`, `sd-pro`) alongside existing chat plans. SD plans show image credit limits instead of token limits.

**Edge Function:**
- `supabase/functions/sd-generate/index.ts` — Supabase Edge Function that:
  1. Authenticates the user via JWT token from Authorization header
  2. Validates the session exists, is active, and hasn't expired
  3. Checks image credit limits
  4. Calls Hugging Face Inference API for the appropriate SD model
  5. Uploads generated images to Supabase Storage bucket `sd-generated-images`
  6. Saves generation records to `image_generations` table
  7. Updates `images_generated` count on `user_sessions`

  Model endpoints:
  - `stable-diffusion-v1-5` → `runwayml/stable-diffusion-v1-5`
  - `stable-diffusion-xl` → `stabilityai/stable-diffusion-xl-base-1.0`
  - `stable-diffusion-3` → `stabilityai/stable-diffusion-3-medium-diffusers`

**Supabase Secrets configured on remote:**
- `HUGGINGFACE_API_KEY` — For Hugging Face Inference API access
- `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_DB_URL`

### 3. Database Migrations

**`20260204000000_add_generation_features.sql`** (renamed from `20260204_add_generation_features.sql`):
- Adds `image_credits_per_hour` and `video_credits_per_hour` columns to `session_config`
- Adds `images_generated` and `videos_generated` columns to `user_sessions`
- Creates `image_generations` table with columns: id, user_id, session_id, prompt, negative_prompt, image_url, model_used, resolution, created_at
- Creates RLS policies on `image_generations` for select, insert, update, delete (users can only access their own)
- Inserts default session configs for image generation plans

**`20260206000000_stable_diffusion_sessions.sql`** (renamed from `20260206_stable_diffusion_sessions.sql`):
- Adds `session_type` column to `user_sessions` (default: 'chat')
- Adds detailed columns to `image_generations`: negative_prompt, steps, cfg_scale, seed, width, height, batch_count, generation_time_ms
- Inserts SD plan configs into `session_config`: sd-basic (20 credits), sd-standard (40 credits), sd-pro (80 credits)
- Creates `image_sessions` table for grouping generations
- Creates `sd-generated-images` storage bucket
- Creates storage policies for upload, view, delete

**`20260213062357_disable_email_verification.sql`**:
- Updates all existing users to have `email_confirmed_at` set (confirms unverified users)

**`20260213070000_auto_confirm_emails.sql`**:
- Creates function `public.auto_confirm_email()` and trigger `auto_confirm_email_trigger` on `auth.users`
- Automatically sets `email_confirmed_at = NOW()` on every new user insert
- This permanently bypasses email verification for all signups

All migrations have been applied to the remote database and are tracked in the migration history.

### 4. Auth Fix in sd-generate Edge Function
The `sd-generate` function had a bug in how it handled the Authorization header. It was using `req.headers.get('Authorization')!` (unsafe non-null assertion, capital A). This was fixed to match the working `chat` function pattern:

```typescript
// BEFORE (broken):
const supabaseClient = createClient(
  Deno.env.get('SUPABASE_URL') ?? '',
  Deno.env.get('SUPABASE_ANON_KEY') ?? '',
  { global: { headers: { Authorization: req.headers.get('Authorization')! } } }
);

// AFTER (fixed):
const authHeader = req.headers.get("authorization");
const token = authHeader?.replace("Bearer ", "");
const supabaseClient = createClient(
  Deno.env.get('SUPABASE_URL') ?? '',
  Deno.env.get('SUPABASE_ANON_KEY') ?? '',
  { global: { headers: { Authorization: `Bearer ${token}` } } }
);
```

The Edge Function has been redeployed to the remote project.

### 5. Deleted Files
These old documentation files were removed as they are no longer needed:
- `HUGGINGFACE_SETUP_GUIDE.md`
- `IMAGE_VIDEO_GENERATION_SPEC.md`
- `IMAGE_VIDEO_SUMMARY.md`
- `IMPLEMENTATION_CHECKLIST.md`
- `IMPLEMENTATION_COMPLETE.md`
- `IMPLEMENTATION_GUIDE.md`

### 6. Known Issue
The `sd-generate` Edge Function may still return 401 errors. The auth header fix has been applied and the function redeployed, but the issue may persist if:
- The user's session token isn't being sent by the Supabase JS SDK when calling `supabase.functions.invoke()`
- The Supabase client isn't properly initialized with the auth session
- There's a CORS or header forwarding issue

If you encounter this, please investigate:
1. Whether `supabase.functions.invoke()` is attaching the `Authorization: Bearer <jwt>` header
2. Whether the Edge Function logs show `Token present: true` or `Token present: false`
3. Consider adding explicit header passing: `supabase.functions.invoke('sd-generate', { body: {...}, headers: { Authorization: \`Bearer \${session.access_token}\` } })`

### 7. App runs on localhost:8080
The development server runs on port 8080, not the Vite default 5173. Any auth redirect URLs should use `http://localhost:8080`.
