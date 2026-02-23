#!/bin/bash
# Setup script for concordance-test-growing
#
# PREREQUISITES:
#   - gh CLI installed and authenticated (brew install gh && gh auth login)
#   - A GitHub repo created: gh repo create tharmer/concordance-test-growing --public
#   - Run from inside the repo directory
#
# USAGE:
#   cd concordance-test-growing
#   bash setup.sh

set -e
REPO="tharmer/concordance-test-growing"  # Change to your org/repo

echo "=== Phase 1: Creating commit history ==="

# Initial commit
git add README.md package.json .gitignore .github/ CONTRIBUTING.md CHANGELOG.md LICENSE docs/ src/ tests/
git commit -m "feat: initial project setup with user service API"

# Simulate development history with mixed commit styles
cat >> src/services/userService.js << 'EOF'

// Pagination support
module.exports.list = (page = 1, limit = 20) => {
  const start = (page - 1) * limit;
  return { users: users.slice(start, start + limit), total: users.length };
};
EOF
git add -A && git commit -m "feat: add pagination to user listing (#1)"

sed -i 's/dev-secret/change-me-in-production/' src/middleware/auth.js 2>/dev/null || sed -i '' 's/dev-secret/change-me-in-production/' src/middleware/auth.js
git add -A && git commit -m "fix(auth): update default secret warning PROJ-12"

echo "const rateLimit = require('express-rate-limit');" > src/middleware/rateLimit.js
cat >> src/middleware/rateLimit.js << 'EOF'
const limiter = rateLimit({ windowMs: 15 * 60 * 1000, max: 100 });
module.exports = { limiter };
EOF
git add -A && git commit -m "feat: add rate limiting middleware (#3)"

cat >> tests/users.test.js << 'EOF'

describe('Pagination', () => {
  test('lists users with pagination', () => {
    const result = require('../src/services/userService').list(1, 10);
    expect(result).toHaveProperty('total');
    expect(result).toHaveProperty('users');
  });
});
EOF
git add -A && git commit -m "test: add pagination tests"

echo "const cors = require('cors');" > src/middleware/cors.js
git add -A && git commit -m "add cors support"

sed -i "s/Internal server error/Something went wrong/" src/index.js 2>/dev/null || sed -i '' "s/Internal server error/Something went wrong/" src/index.js
git add -A && git commit -m "fix: improve error messages (#5)"

echo "const { createLogger } = require('./logger');" > src/middleware/logging.js
git add -A && git commit -m "feat(logging): add request logging with correlation IDs PROJ-23"

mkdir -p src/validators
echo "module.exports.validateEmail = (email) => /^[^@]+@[^@]+$/.test(email);" > src/validators/email.js
git add -A && git commit -m "feat: add email validation (#7)"

cat > src/validators/password.js << 'EOF'
module.exports.validatePassword = (pw) => pw && pw.length >= 8;
EOF
git add -A && git commit -m "feat: add password validation PROJ-28"

echo "// health check endpoint" >> src/index.js
git add -A && git commit -m "updated health check"

cat >> tests/users.test.js << 'EOF'

describe('Email Validation', () => {
  const { validateEmail } = require('../src/validators/email');
  test('accepts valid email', () => expect(validateEmail('a@b.com')).toBe(true));
  test('rejects invalid email', () => expect(validateEmail('invalid')).toBe(false));
});
EOF
git add -A && git commit -m "test: add email validation tests (#9)"

echo "const helmet = require('helmet');" > src/middleware/security.js
git add -A && git commit -m "chore: add security headers middleware"

sed -i 's/1h/2h/' src/routes/auth.js 2>/dev/null || sed -i '' 's/1h/2h/' src/routes/auth.js
git add -A && git commit -m "fix(auth): extend token expiry to 2 hours PROJ-31"

echo "module.exports.sanitize = (obj) => JSON.parse(JSON.stringify(obj));" > src/utils/sanitize.js 2>/dev/null
mkdir -p src/utils && echo "module.exports.sanitize = (obj) => JSON.parse(JSON.stringify(obj));" > src/utils/sanitize.js
git add -A && git commit -m "feat: add input sanitization utility (#11)"

echo "// TODO: add role checks" >> src/middleware/auth.js
git add -A && git commit -m "added TODO for role checks"

cat >> tests/users.test.js << 'EOF'

describe('Password Validation', () => {
  const { validatePassword } = require('../src/validators/password');
  test('accepts strong password', () => expect(validatePassword('12345678')).toBe(true));
  test('rejects short password', () => expect(validatePassword('123')).toBe(false));
});
EOF
git add -A && git commit -m "test: password validation coverage PROJ-35"

echo "const compression = require('compression');" > src/middleware/compression.js
git add -A && git commit -m "feat: add response compression (#13)"

sed -i 's/change-me-in-production/set-JWT_SECRET-env-var/' src/middleware/auth.js 2>/dev/null || sed -i '' 's/change-me-in-production/set-JWT_SECRET-env-var/' src/middleware/auth.js
git add -A && git commit -m "fix: clarify JWT secret configuration"

echo "module.exports.formatResponse = (data, meta) => ({ data, meta, timestamp: Date.now() });" > src/utils/response.js
git add -A && git commit -m "feat(api): standardize response format (#14)"

echo "module.exports.requestId = (req, res, next) => { req.id = Date.now().toString(36); next(); };" > src/middleware/requestId.js
git add -A && git commit -m "feat: add request ID middleware PROJ-40"

echo "// graceful shutdown handler" >> src/index.js
git add -A && git commit -m "chore: add graceful shutdown handling"

echo "module.exports.cache = new Map();" > src/utils/cache.js
git add -A && git commit -m "feat: add simple in-memory cache (#16)"

git push -u origin main

echo ""
echo "=== Phase 2: Creating issues ==="

# Bug issues (will be closed quickly)
gh issue create --repo "$REPO" --title "Login returns 500 when email is empty" --label "bug" --body "Steps to reproduce: POST /api/auth/login with empty body"
gh issue close 1 --repo "$REPO"

gh issue create --repo "$REPO" --title "Token refresh fails after password change" --label "bug" --body "After changing password, existing refresh tokens should be invalidated"
gh issue close 2 --repo "$REPO"

gh issue create --repo "$REPO" --title "User deletion doesn't clean up sessions" --label "bug" --body "Active sessions persist after user account deletion"
gh issue close 3 --repo "$REPO"

# Tech debt issue
gh issue create --repo "$REPO" --title "Refactor auth middleware to support multiple strategies" --label "tech-debt" --body "Current auth only supports JWT. Need to abstract for OAuth, API keys."

# Feature issues
gh issue create --repo "$REPO" --title "Add user search endpoint" --body "Need ability to search users by name/email with fuzzy matching"
gh issue create --repo "$REPO" --title "Implement password reset flow" --body "Email-based password reset with time-limited tokens"
gh issue create --repo "$REPO" --title "Add API rate limit headers to responses" --body "Include X-RateLimit-Remaining and X-RateLimit-Reset headers"
gh issue create --repo "$REPO" --title "Support user profile images" --body "Allow image upload, store in S3, serve via CDN"
gh issue create --repo "$REPO" --title "Add request/response logging" --body "Log all API requests with timing, status codes, correlation IDs"
gh issue create --repo "$REPO" --title "Implement role-based access control" --body "Support admin, editor, viewer roles with permission checks"

echo ""
echo "=== Phase 3: Creating releases ==="

git tag -a v1.0.0 -m "v1.0.0: Initial release"
git push origin v1.0.0
gh release create v1.0.0 --repo "$REPO" --title "v1.0.0" --notes "Initial release of User Service API.

Features:
- User CRUD operations
- JWT authentication
- Basic input validation"

git tag -a v1.1.0 -m "v1.1.0"
git push origin v1.1.0
gh release create v1.1.0 --repo "$REPO" --title "v1.1.0" --notes "Added pagination, rate limiting, and improved error handling."

git tag -a v1.2.0 -m "v1.2.0"
git push origin v1.2.0
gh release create v1.2.0 --repo "$REPO" --title "v1.2.0" --notes "Short note."

echo ""
echo "=== Phase 4: Branch protection ==="
echo ""
echo "⚠️  Branch protection must be set manually in GitHub:"
echo "   Go to: https://github.com/$REPO/settings/branches"
echo "   Add rule for 'main':"
echo "   ✅ Require pull request reviews (1 reviewer)"
echo "   ✅ Require status checks to pass"
echo "   ❌ Do NOT require 2 reviewers"
echo "   ❌ Do NOT enforce for admins"
echo ""
echo "=== Phase 5: Create PRs (needs a second branch) ==="
echo ""
echo "To create merged PRs with reviews, run these manually:"
echo ""
echo "  git checkout -b feat/example-pr"
echo "  echo '// new feature' >> src/index.js"
echo "  git add -A && git commit -m 'feat: example feature'"
echo "  git push origin feat/example-pr"
echo "  gh pr create --title 'feat: example feature' --body 'Adds example feature' --repo $REPO"
echo "  # Have a second account review and approve, then merge"
echo ""
echo "Repeat 10-15 times with varied branch names and PR sizes."
echo "Dependabot will also create PRs automatically if dependencies have updates."
echo ""
echo "✅ Growing repo setup complete!"
