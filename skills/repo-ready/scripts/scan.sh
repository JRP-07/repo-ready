#!/usr/bin/env bash
set -u

dir="${1:-.}"
cd "$dir" 2>/dev/null || { echo "Not a directory: $dir" >&2; exit 2; }

high=0
warn=0
is_git=0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 && git rev-parse --verify -q HEAD >/dev/null && is_git=1

section() { printf '\n== %s\n' "$1"; }
mask() {
    awk -F'\t' '{
        m = $NF
        if (match(m, /["\047][^"\047]+["\047]/)) {
            v = substr(m, RSTART + 1, RLENGTH - 2)
            m = substr(m, 1, RSTART) substr(v, 1, 4) "…" substr(m, RSTART + RLENGTH - 1)
        } else if (length(m) > 4) m = substr(m, 1, 4) "…"
        $NF = m; print
    }' OFS='  '
}

list_files() {
    if [ "$is_git" = 1 ] || git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        git ls-files -z -co --exclude-standard
    else
        find . -type d \( -name .git -o -name node_modules -o -name .venv -o -name venv -o -name __pycache__ \) -prune -o -type f -print0 | sed -z 's#^\./##'
    fi
}

patterns=(
    "aws-access-key|AKIA[0-9A-Z]{16}"
    "google-api-key|AIza[0-9A-Za-z_-]{35}"
    "sk-style-key (OpenAI/Anthropic/OpenRouter)|sk-[A-Za-z0-9_-]{20,}"
    "github-token|(gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{40,})"
    "slack-token|xox[baprs]-[A-Za-z0-9-]{10,}"
    "stripe-live-key|[rs]k_live_[A-Za-z0-9]{20,}"
    "private-key-block|-----BEGIN [A-Z ]*PRIVATE KEY-----"
    "jwt (Supabase/Firebase service keys)|eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}"
    "hardcoded-credential|(password|passwd|secret|api_?key|access_?token|auth_?token)[\"']?[[:space:]]*[:=][[:space:]]*[\"'][^\"'[:space:]]{8,}[\"']"
)

sensitive_names='(^|/)(\.env(\.[^/]*)?|[^/]*\.(pem|key|p12|pfx|keystore|jks|sqlite|sqlite3|db)|id_(rsa|dsa|ecdsa|ed25519)[^/]*|credentials\.json|service-account[^/]*\.json|[^/]*_key|clave[^/]*|secrets?\.[^/]*|\.npmrc|\.pypirc|\.netrc)$'
safe_names='\.(example|sample|template|dist)$|\.pub$|/?\.env\.example$'
leftover_names='(\.bak|~|\.orig|\.swp|\.swo|\.log|\.DS_Store|Thumbs\.db)$|(^|/)(node_modules|__pycache__|\.venv|venv|\.idea|\.vscode)/'

echo "repo-ready scan: $(pwd)"
[ "$is_git" = 1 ] && echo "git: $(git rev-list --all --count) commits, branch $(git rev-parse --abbrev-ref HEAD)" || echo "git: no commits (working tree only)"

section "Secrets in current files"
hits=""
for p in "${patterns[@]}"; do
    name="${p%%|*}"; re="${p#*|}"
    out=$(list_files | xargs -0 -r grep -IniHoE -e "$re" 2>/dev/null | awk -v n="$name" -F: '{ f=$1; l=$2; $1=""; $2=""; sub(/^::/, ""); print f ":" l "\t" n "\t" $0 }' OFS=: | mask)
    [ -n "$out" ] && hits+="$out"$'\n'
done
if [ -n "$hits" ]; then printf '%s' "$hits" | sort -u; high=$((high + $(printf '%s' "$hits" | sort -u | grep -c .))); else echo "none"; fi

if [ "$is_git" = 1 ]; then
    section "Secrets in git history (all commits)"
    hits=""
    for p in "${patterns[@]}"; do
        name="${p%%|*}"; re="${p#*|}"
        out=$(git rev-list --all | xargs -r git grep -IioE -e "$re" 2>/dev/null | awk -v n="$name" '{
            r = substr($0, 1, 7); rest = substr($0, index($0, ":") + 1)
            f = rest; sub(/:.*/, "", f); m = substr(rest, length(f) + 2)
            k = f SUBSEP m
            if (!(k in first)) { first[k] = r; order[++c] = k; file[k] = f; match_[k] = m }
            commits[k]++
        } END { for (i = 1; i <= c; i++) { k = order[i]; print file[k] " (history, " commits[k] " commits, e.g. " first[k] ")\t" n "\t" match_[k] } }' | mask)
        [ -n "$out" ] && hits+="$out"$'\n'
    done
    if [ -n "$hits" ]; then printf '%s' "$hits" | sort -u; high=$((high + $(printf '%s' "$hits" | sort -u | grep -c .))); else echo "none"; fi
fi

section "Sensitive files"
cur=$(list_files | tr '\0' '\n' | grep -E "$sensitive_names" | grep -vE "$safe_names")
if [ -n "$cur" ]; then echo "$cur" | sed 's/^/would be published: /'; high=$((high + $(echo "$cur" | grep -c .))); fi
if [ "$is_git" = 1 ]; then
    past=$(git log --all --name-only --format= | sort -u | grep -E "$sensitive_names" | grep -vE "$safe_names")
    [ -n "$past" ] && echo "$past" | sed 's/^/in history: /' && high=$((high + $(echo "$past" | grep -c .)))
fi
[ -z "$cur" ] && { [ "$is_git" = 0 ] || [ -z "${past:-}" ]; } && echo "none"

if [ "$is_git" = 1 ]; then
    section "Commit emails"
    echo "current user.email: $(git config user.email || echo '(not set)')"
    emails=$(git log --all --format='%ae%n%ce' | sort -u)
    private=$(echo "$emails" | grep -vE '@users\.noreply\.github\.com$|^noreply@github\.com$|^noreply@')
    echo "$emails" | sed 's/^/  /'
    if [ -n "$private" ]; then echo "personal emails exposed in history: $(echo "$private" | grep -c .)"; warn=$((warn + 1)); fi
fi

section "Personal paths in files"
pp=$(list_files | xargs -0 -r grep -IlE '/home/[a-z_][a-z0-9_-]*/|/Users/[A-Za-z][^/]*/|[Cc]:\\\\?Users\\\\?[A-Za-z]' 2>/dev/null)
if [ -n "$pp" ]; then echo "$pp" | sed 's/^/  /'; warn=$((warn + 1)); else echo "none"; fi

section "Large files (> 5 MB)"
big=$(list_files | xargs -0 -r stat -c '%s %n' 2>/dev/null | awk '$1 > 5242880 { printf "  %.1f MB  %s\n", $1/1048576, substr($0, index($0, " ") + 1) }')
if [ "$is_git" = 1 ]; then
    big+=$(git rev-list --objects --all | git cat-file --batch-check='%(objecttype) %(objectsize) %(rest)' | awk '$1 == "blob" && $2 > 5242880 { printf "\n  %.1f MB  %s (in history)", $2/1048576, $3 }' | sort -u)
fi
if [ -n "$big" ]; then echo "$big" | grep .; warn=$((warn + 1)); else echo "none"; fi

section "Leftovers (backups, logs, build output)"
lo=$(list_files | tr '\0' '\n' | grep -E "$leftover_names")
if [ -n "$lo" ]; then echo "$lo" | sed 's/^/  /' | head -50; warn=$((warn + 1)); else echo "none"; fi

section "Project files"
for f in LICENSE README CONTRIBUTING SECURITY .gitignore; do
    if compgen -G "$f*" >/dev/null || compgen -G "${f,,}*" >/dev/null; then echo "  [x] $f"; else echo "  [ ] $f"; fi
done
[ -d .github/ISSUE_TEMPLATE ] && echo "  [x] issue templates" || echo "  [ ] issue templates"

if command -v gitleaks >/dev/null 2>&1; then
    section "gitleaks"
    gitleaks git --redact --no-banner . 2>&1 | tail -5 || gitleaks detect --redact --no-banner --source . 2>&1 | tail -5
fi

section "Summary"
echo "high: $high   warnings: $warn"
[ "$high" -gt 0 ] && echo "Do not publish until every high finding is fixed. Committed secrets must be revoked at the provider." && exit 1
exit 0
