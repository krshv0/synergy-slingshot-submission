# Supabase Migration Guide

## Quick Start

Run the automated setup script:
```bash
./setup-supabase.sh
```

This script will:
- ✓ Check Supabase CLI installation
- ✓ Link your project to remote Supabase
- ✓ Push all migrations to the database
- ✓ Provide manual setup instructions

## Manual Steps (Required)

After running the script, you MUST complete these steps:

### 1. Enable Email Authentication
1. Go to: https://supabase.com/dashboard/project/zaxowtufvxvijyejggsl/auth/providers
2. Click on **Email** provider
3. Enable it
4. **Important**: Disable "Confirm email" for testing (or set up SMTP for production)
5. Click "Save"

### 2. Configure URL Settings
1. Go to: https://supabase.com/dashboard/project/zaxowtufvxvijyejggsl/auth/url-configuration
2. Set **Site URL** to your production URL (or `http://localhost:5173` for development)
3. Add **Redirect URLs**:
   - `http://localhost:5173/home`
   - Your production URL + `/home`
4. Click "Save"

## Troubleshooting

### "User already registered" Error
- Users from the old Lovable project don't exist in the new project
- Re-register with the same email

### "Email not authorized" Error
- Ensure Email provider is enabled in Authentication settings
- Check that email confirmation is disabled (for testing)

### Migration Errors
```bash
# Check what migrations need to be applied
supabase db diff --linked --schema public

# Manually apply a specific migration
supabase db push --include-all
```

### Database Password Issues
If you forgot your database password:
1. Go to: https://supabase.com/dashboard/project/zaxowtufvxvijyejggsl/settings/database
2. Click "Reset database password"
3. Re-run: `supabase link --project-ref zaxowtufvxvijyejggsl`

## Verify Setup

Test that everything works:

```bash
# Start your development server
npm run dev

# Try these actions in your app:
# 1. Sign up with a new email/password
# 2. Sign in with those credentials
# 3. Check that sessions are created in the database
```

## Database Schema

Your migrations include:
- `user_sessions` - Tracks user AI model usage sessions
- `session_config` - Stores plan limits and configurations
- `stable_diffusion_sessions` - Image generation tracking
- RLS policies for secure data access

## Useful Commands

```bash
# Check database connection
supabase db ping

# View all migrations status
supabase migration list

# Pull database schema changes
supabase db pull

# Open database in browser
supabase db studio
```

## Project Configuration

Your `.env` file contains:
- `VITE_SUPABASE_URL`: https://zaxowtufvxvijyejggsl.supabase.co
- `VITE_SUPABASE_PUBLISHABLE_KEY`: Your anon/public key
- `VITE_SUPABASE_PROJECT_ID`: zaxowtufvxvijyejggsl

These are correctly configured and don't need changes.
