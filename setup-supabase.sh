#!/bin/bash

# Supabase Migration Setup Script
# This script automates the migration from Lovable to your own Supabase project

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Supabase Project Migration Setup Script        ║${NC}"
echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
echo ""

# Check if Supabase CLI is installed
echo -e "${YELLOW}[1/5] Checking Supabase CLI installation...${NC}"
if ! command -v supabase &> /dev/null; then
    echo -e "${RED}Error: Supabase CLI is not installed.${NC}"
    echo -e "${YELLOW}Install it with: brew install supabase/tap/supabase${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Supabase CLI found ($(supabase --version))${NC}"
echo ""

# Load project configuration
PROJECT_ID="zaxowtufvxvijyejggsl"
echo -e "${YELLOW}[2/5] Project Configuration${NC}"
echo -e "  Project ID: ${GREEN}${PROJECT_ID}${NC}"
echo ""

# Check if already linked
echo -e "${YELLOW}[3/5] Checking project link status...${NC}"
if supabase status 2>&1 | grep -q "Cannot connect to the Docker daemon"; then
    echo -e "${BLUE}ℹ Not running locally (remote mode)${NC}"

    # Try to check if linked to remote
    if grep -q "project_id" supabase/config.toml 2>/dev/null; then
        echo -e "${GREEN}✓ Project already configured in config.toml${NC}"
    else
        echo -e "${YELLOW}⚠ Project not linked. Linking now...${NC}"
        echo ""
        echo -e "${BLUE}You will be prompted for your database password.${NC}"
        echo -e "${BLUE}This is the password you set when creating your Supabase project.${NC}"
        echo ""

        if supabase link --project-ref "$PROJECT_ID"; then
            echo -e "${GREEN}✓ Successfully linked to Supabase project${NC}"
        else
            echo -e "${RED}✗ Failed to link project${NC}"
            echo -e "${YELLOW}Please run manually: supabase link --project-ref $PROJECT_ID${NC}"
            exit 1
        fi
    fi
else
    echo -e "${GREEN}✓ Supabase is already configured${NC}"
fi
echo ""

# Push migrations
echo -e "${YELLOW}[4/5] Pushing migrations to remote database...${NC}"
echo -e "${BLUE}This will apply all SQL migrations in supabase/migrations/${NC}"
echo ""

if supabase db push; then
    echo -e "${GREEN}✓ All migrations applied successfully${NC}"
else
    echo -e "${RED}✗ Failed to push migrations${NC}"
    echo ""
    echo -e "${YELLOW}Common fixes:${NC}"
    echo -e "  1. Check your database password"
    echo -e "  2. Verify migrations don't have syntax errors"
    echo -e "  3. Check if migrations were partially applied"
    echo ""
    echo -e "${YELLOW}To see what migrations need to be applied:${NC}"
    echo -e "  supabase db diff --linked --schema public"
    exit 1
fi
echo ""

# Manual steps reminder
echo -e "${YELLOW}[5/5] Manual Configuration Required${NC}"
echo -e "${RED}⚠ The following steps MUST be completed manually:${NC}"
echo ""
echo -e "${BLUE}1. Enable Email Authentication:${NC}"
echo -e "   → Go to: ${GREEN}https://supabase.com/dashboard/project/${PROJECT_ID}/auth/providers${NC}"
echo -e "   → Enable the ${YELLOW}Email${NC} provider"
echo -e "   → Configure email confirmation settings (disable for testing)"
echo -e "   → Save changes"
echo ""
echo -e "${BLUE}2. (Optional) Configure Email Templates:${NC}"
echo -e "   → Go to: ${GREEN}https://supabase.com/dashboard/project/${PROJECT_ID}/auth/templates${NC}"
echo -e "   → Customize confirmation and password reset emails"
echo ""
echo -e "${BLUE}3. (Optional) Configure Site URL:${NC}"
echo -e "   → Go to: ${GREEN}https://supabase.com/dashboard/project/${PROJECT_ID}/auth/url-configuration${NC}"
echo -e "   → Set Site URL to your app's URL"
echo -e "   → Add redirect URLs for development (e.g., http://localhost:5173)"
echo ""

# Verification
echo -e "${GREEN}═══════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ Automated setup complete!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo -e "  1. Complete the manual configuration steps above"
echo -e "  2. Run: ${GREEN}npm run dev${NC} to start your application"
echo -e "  3. Try signing up a new user to test authentication"
echo ""
echo -e "${BLUE}To verify database schema:${NC}"
echo -e "  supabase db diff --linked"
echo ""
echo -e "${BLUE}To check for any pending migrations:${NC}"
echo -e "  supabase db pull"
echo ""
