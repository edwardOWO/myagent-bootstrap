---
name: tinyurl-cli
description: "Shorten URLs using TinyURL, is.gd, or v.gd free APIs. Use when the user asks to shorten, truncate, or make a short link for a URL (縮短網址、短連結、tinyurl、is.gd), or to create a compact link for sharing on social media, messages, or documents."
---

# TinyURL — URL Shortening

Shorten URLs via free public APIs. No account or API key required.

## Quick start

Use the bundled script (handles encoding and error checks):

```bash
scripts/shorten.sh <url> [provider]   # provider: tinyurl (default) | isgd | vgd
```

Example:

```bash
$ scripts/shorten.sh "https://example.com/some/long/path"
https://tinyurl.com/peakb
```

## Providers

| Provider | Endpoint | Notes |
|----------|----------|-------|
| tinyurl | `https://tinyurl.com/api-create.php?url=<url>` | Returns plain-text URL; errors return plain text instead of a URL |
| is.gd | `https://is.gd/create.php?format=simple&url=<url>` | Requires URL-encoding the target; supports custom alias via `&shorturl=` |
| v.gd | `https://v.gd/create.php?format=simple&url=<url>` | Same API shape as is.gd |

## Guidelines

- URL-encode the target URL before sending (the bundled script does this automatically for is.gd/v.gd).
- Always report the shortened URL back to the user verbatim; confirm which provider was used if it wasn't the default.
- If a request fails, the script prints the provider's error to stderr and exits non-zero — retry once with a different provider (tinyurl → isgd) before reporting failure.
- Do not shorten URLs to malicious, phishing, or content-violating destinations; refuse such requests.

## Fallback

If the bundled script is unavailable, call the APIs directly with `curl`:

```bash
curl -s "https://tinyurl.com/api-create.php?url=<url-encoded-target>"
```

Check the response starts with `https://tinyurl.com/` — anything else is an error message.