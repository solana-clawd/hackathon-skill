#!/usr/bin/env bash
set -uo pipefail

# Pre-submission checklist validator
# Run from project root before submitting to Colosseum

echo "🔍 Hackathon Submission Validator"
echo "================================="
echo ""

PASS=0
FAIL=0
WARN=0

check_pass() { echo "  ✅ $1"; ((PASS++)); }
check_fail() { echo "  ❌ $1"; ((FAIL++)); }
check_warn() { echo "  ⚠️  $1"; ((WARN++)); }

# --- README ---
echo "📄 README"
if [ -f README.md ]; then
    check_pass "README.md exists"

    # Check for key sections
    if grep -qi "problem\|what.*solve" README.md; then
        check_pass "Problem section found"
    else
        check_fail "Missing problem/motivation section"
    fi

    if grep -qi "solution\|how.*work" README.md; then
        check_pass "Solution section found"
    else
        check_fail "Missing solution section"
    fi

    if grep -qi "demo\|video\|live" README.md; then
        check_pass "Demo section found"
    else
        check_fail "Missing demo link/video section"
    fi

    if grep -qi "getting started\|install\|setup\|prerequisites" README.md; then
        check_pass "Setup instructions found"
    else
        check_fail "Missing setup/installation instructions"
    fi

    if grep -qi "team\|author\|built by" README.md; then
        check_pass "Team section found"
    else
        check_warn "Missing team section (recommended)"
    fi

    if grep -qi "architecture\|design\|how it works" README.md; then
        check_pass "Architecture section found"
    else
        check_warn "Missing architecture section (recommended)"
    fi

    # Check for placeholder text
    if grep -q "\[URL\]\|\[YOUR\]\|TODO\|FIXME\|coming soon" README.md; then
        check_warn "README contains placeholder text (TODO/[URL]/[YOUR])"
    fi
else
    check_fail "README.md not found"
fi
echo ""

# --- Program Build ---
echo "🔨 Program Build"
if [ -f Anchor.toml ]; then
    check_pass "Anchor.toml exists"

    if command -v anchor &>/dev/null; then
        if anchor build 2>/dev/null; then
            check_pass "Program builds successfully"
        else
            check_fail "Program build failed (run 'anchor build' to see errors)"
        fi
    else
        check_warn "Anchor CLI not available — cannot verify build"
    fi

    # Check for program ID
    LIB_RS=$(find programs -name "lib.rs" 2>/dev/null | head -1)
    if [ -n "$LIB_RS" ]; then
        if grep -q 'declare_id!("1111' "$LIB_RS" 2>/dev/null; then
            check_warn "Program ID looks like placeholder (deploy first)"
        else
            check_pass "Program ID set in lib.rs"
        fi
    fi
else
    check_fail "Anchor.toml not found (not an Anchor project?)"
fi
echo ""

# --- Tests ---
echo "🧪 Tests"
TEST_FILES=$(find tests -name "*.ts" -o -name "*.js" 2>/dev/null | head -5)
if [ -n "$TEST_FILES" ]; then
    check_pass "Test files found"

    if command -v anchor &>/dev/null; then
        if anchor test --skip-deploy 2>/dev/null; then
            check_pass "Tests pass"
        else
            check_warn "Tests failed or couldn't run (check manually with 'anchor test')"
        fi
    else
        check_warn "Anchor CLI not available — cannot run tests"
    fi
else
    check_fail "No test files found in tests/"
fi
echo ""

# --- Frontend ---
echo "🎨 Frontend"
FRONTEND_DIR=""
for dir in app frontend client web; do
    if [ -d "$dir" ] && [ -f "$dir/package.json" ]; then
        FRONTEND_DIR="$dir"
        break
    fi
done

if [ -n "$FRONTEND_DIR" ]; then
    check_pass "Frontend found in $FRONTEND_DIR/"

    if [ -d "$FRONTEND_DIR/node_modules" ]; then
        check_pass "Dependencies installed"
    else
        check_warn "Dependencies not installed (run 'npm install' in $FRONTEND_DIR/)"
    fi

    if command -v npm &>/dev/null; then
        cd "$FRONTEND_DIR"
        if npm run build 2>/dev/null; then
            check_pass "Frontend builds successfully"
        else
            check_warn "Frontend build failed (check manually)"
        fi
        cd ..
    fi
else
    check_warn "No frontend directory found (app/, frontend/, client/, web/)"
fi
echo ""

# --- License ---
echo "📜 License"
if [ -f LICENSE ] || [ -f LICENSE.md ] || [ -f LICENSE.txt ]; then
    check_pass "License file exists"
else
    check_warn "No license file (add MIT LICENSE)"
fi
echo ""

# --- .gitignore ---
echo "🙈 .gitignore"
if [ -f .gitignore ]; then
    check_pass ".gitignore exists"

    if grep -q "node_modules" .gitignore; then
        check_pass "node_modules/ in .gitignore"
    else
        check_fail "node_modules/ not in .gitignore"
    fi

    if grep -q "target" .gitignore; then
        check_pass "target/ in .gitignore"
    else
        check_fail "target/ not in .gitignore"
    fi

    # Check that they're not committed
    if [ -d node_modules ]; then
        if git ls-files --error-unmatch node_modules 2>/dev/null; then
            check_fail "node_modules/ is tracked by git!"
        fi
    fi
    if [ -d target ]; then
        if git ls-files --error-unmatch target 2>/dev/null; then
            check_fail "target/ is tracked by git!"
        fi
    fi
else
    check_fail ".gitignore not found"
fi
echo ""

# --- Demo ---
echo "🎬 Demo"
DEMO_FOUND=false
if [ -f README.md ]; then
    if grep -qiE "https?://[^ ]*\.(vercel|netlify|github\.io|surge|render)" README.md; then
        check_pass "Live demo URL found in README"
        DEMO_FOUND=true
    fi
    if grep -qiE "https?://(youtube|youtu\.be|loom|vimeo)" README.md; then
        check_pass "Demo video link found in README"
        DEMO_FOUND=true
    fi
fi
if [ "$DEMO_FOUND" = false ]; then
    check_fail "No demo URL or video link found in README"
fi
echo ""

# --- Git ---
echo "📦 Git"
if [ -d .git ]; then
    check_pass "Git repository initialized"

    COMMIT_COUNT=$(git rev-list --count HEAD 2>/dev/null || echo 0)
    if [ "$COMMIT_COUNT" -gt 5 ]; then
        check_pass "Good commit history ($COMMIT_COUNT commits)"
    elif [ "$COMMIT_COUNT" -gt 1 ]; then
        check_warn "Few commits ($COMMIT_COUNT) — more history looks more professional"
    else
        check_warn "Only 1 commit — consider breaking work into meaningful commits"
    fi

    # Check for secrets
    if grep -r "SECRET\|PRIVATE.*KEY\|sk_\|mnemonic" --include="*.ts" --include="*.js" --include="*.tsx" --include="*.json" -l 2>/dev/null | grep -v node_modules | grep -v ".env" | head -1 >/dev/null 2>&1; then
        check_fail "Possible secrets found in source files!"
    else
        check_pass "No obvious secrets in source files"
    fi
else
    check_fail "Not a git repository"
fi
echo ""

# --- Summary ---
echo "================================="
echo "📊 Results: ✅ $PASS passed | ❌ $FAIL failed | ⚠️  $WARN warnings"
echo ""

if [ "$FAIL" -eq 0 ]; then
    echo "🎉 Looking good! Ready to submit."
elif [ "$FAIL" -le 2 ]; then
    echo "⚡ Almost there! Fix the failures above before submitting."
else
    echo "🔧 Several issues to fix. Address the ❌ items before submitting."
fi
echo ""
