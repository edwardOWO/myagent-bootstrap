---
name: s3
description: >
  AWS S3 operations via AWS CLI — list, upload, download, delete, sync, copy, move,
  presigned URLs, metadata, bucket management, versioning, multipart uploads, lifecycle
  rules, encryption, storage classes, tags, and public access controls. Use when the user
  mentions S3, AWS storage, object storage, bucket, or any file operation against
  s3:// paths. Triggers: "S3", "bucket", "upload to S3", "download from S3", "presign",
  "lifecycle", "versioning", "storage class", "s3 sync", "AWS storage".
---

# AWS S3 Operations

## Quick Setup

Run the interactive setup wizard to configure credentials and endpoint:

```bash
bash <skill_dir>/scripts/s3.sh setup
```

The wizard will:
1. Install AWS CLI if not present
2. Prompt for access key and secret key
3. Let you select your S3 provider (TWCC COS, AWS S3, MinIO, R2, or custom)
4. Ask for region
5. Test the connection

Or test an existing configuration:

```bash
bash <skill_dir>/scripts/s3.sh test
```

## Prerequisites

Credentials are configured in `~/.aws/credentials`:

```ini
[default]
aws_access_key_id = YOUR_ACCESS_KEY
aws_secret_access_key = YOUR_SECRET_KEY
```

The S3 endpoint is set to `https://cos.twcc.ai` (TWCC COS, S3-compatible).
Override with `S3_ENDPOINT_URL` env var for other providers (AWS S3, MinIO, R2, etc.).

## Helper Script

All common operations are wrapped in `scripts/s3.sh` for convenience.

```bash
# List all buckets
bash <skill_dir>/scripts/s3.sh ls-buckets

# List objects (optionally filtered by prefix)
bash <skill_dir>/scripts/s3.sh ls
bash <skill_dir>/scripts/s3.sh ls my-prefix/

# Upload / download
bash <skill_dir>/scripts/s3.sh upload ./file.txt s3://bucket/path/file.txt
bash <skill_dir>/scripts/s3.sh download s3://bucket/path/file.txt ./file.txt

# Delete
bash <skill_dir>/scripts/s3.sh rm s3://bucket/path/file.txt
bash <skill_dir>/scripts/s3.sh rm-recursive s3://bucket/prefix/

# Sync (idempotent, --delete for sync)
bash <skill_dir>/scripts/s3.sh sync ./local-dir s3://bucket/remote-prefix/
bash <skill_dir>/scripts/s3.sh sync-back s3://bucket/prefix/ ./local-dir

# Presigned URL (default 7 days)
bash <skill_dir>/scripts/s3.sh url s3://bucket/key --expire 3600

# Stream content to stdout
bash <skill_dir>/scripts/s3.sh cat s3://bucket/key

# Object metadata
bash <skill_dir>/scripts/s3.sh head s3://bucket/key

# Prefix total size
bash <skill_dir>/scripts/s3.sh size s3://bucket/prefix/

# Create folder placeholder
bash <skill_dir>/scripts/s3.sh mkdir s3://bucket/new-folder/

# Copy / move
bash <skill_dir>/scripts/s3.sh cp s3://bucket/src s3://bucket/dst
bash <skill_dir>/scripts/s3.sh mv s3://bucket/src s3://bucket/dst

# Search keys by pattern
bash <skill_dir>/scripts/s3.sh find "*.csv" s3://bucket/data/
```

## Direct AWS CLI Commands

For operations not covered by the helper script, use `aws s3` or `aws s3api` directly:

```bash
# List buckets
aws s3 ls

# Upload with metadata
aws s3 cp file.txt s3://bucket/key --metadata "author=bot,version=2"

# Download with metadata preserved
aws s3 cp s3://bucket/key ./file.txt

# List with recursive and size
aws s3 ls s3://bucket/prefix/ --recursive --summarize --human-readable

# Copy between buckets
aws s3 cp s3://bucket-a/key s3://bucket-b/key

# Sync with exclusion
aws s3 sync ./local s3://bucket/prefix --exclude "*.tmp" --include "*.json"
```

## Advanced Operations

For bucket management, versioning, multipart uploads, lifecycle rules, encryption, storage classes, tags, public access, website hosting, and cross-region replication — see [references/advanced.md](references/advanced.md).