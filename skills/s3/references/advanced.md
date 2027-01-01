# S3 Advanced Operations

## Bucket Management

### Create bucket (with region)
```bash
aws s3api create-bucket --bucket my-bucket --region ap-northeast-1
# For us-east-1, omit CreateBucketConfiguration
```

### Delete bucket (must be empty first)
```bash
aws s3 rm s3://my-bucket --recursive
aws s3api delete-bucket --bucket my-bucket
```

### List bucket location
```bash
aws s3api get-bucket-location --bucket my-bucket
```

### Set bucket CORS
```bash
aws s3api put-bucket-cors --bucket my-bucket --cors-configuration '{
  "CORSRules": [{
    "AllowedOrigins": ["*"],
    "AllowedMethods": ["GET", "PUT"],
    "AllowedHeaders": ["*"]
  }]
}'
```

## Versioning

### Enable versioning
```bash
aws s3api put-bucket-versioning --bucket my-bucket --versioning-configuration Status=Enabled
```

### List versions
```bash
aws s3api list-object-versions --bucket my-bucket --prefix some/key
```

### Delete version
```bash
aws s3api delete-object --bucket my-bucket --key some/key --version-id VERSION_ID
```

## Multipart Upload

### Large file upload (auto-handled by AWS CLI for files > 8MB)
```bash
aws s3 cp bigfile.tar.gz s3://my-bucket/path/
# AWS CLI auto-thresholds to multipart for large files
```

### Configure multipart threshold and chunk size
```bash
export AWS_CHUNK_SIZE=100MB        # chunk size (default 8MB)
export AWS_MAX_UPLOAD_CONCURRENCY=10
```

### List multipart uploads
```bash
aws s3api list-multipart-uploads --bucket my-bucket
```

### Abort a stuck multipart upload
```bash
aws s3api abort-multipart-upload --bucket my-bucket --key some/key --upload-id UPLOAD_ID
```

## Lifecycle Rules

### Set lifecycle policy
```bash
aws s3api put-bucket-lifecycle-configuration --bucket my-bucket --lifecycle-configuration '{
  "Rules": [{
    "ID": "ArchiveOldLogs",
    "Filter": {"Prefix": "logs/"},
    "Status": "Enabled",
    "Transitions": [{
      "Days": 30,
      "StorageClass": "STANDARD_IA"
    }, {
      "Days": 90,
      "StorageClass": "GLACIER"
    }],
    "Expiration": {"Days": 365}
  }]
}'
```

### List lifecycle rules
```bash
aws s3api get-bucket-lifecycle-configuration --bucket my-bucket
```

## Presigned URLs

### Generate presigned URL (CLI)
```bash
# 7 days (604800 seconds)
aws s3 presign s3://bucket/key --expires-in 604800

# 1 hour
aws s3 presign s3://bucket/key --expires-in 3600
```

### Upload via presigned URL
```bash
URL=$(aws s3 presign s3://bucket/key --expires-in 3600)
curl -X PUT -T file.txt "$URL"
```

## Storage Classes

### Set storage class on upload
```bash
aws s3 cp file.tar.gz s3://bucket/key --storage-class STANDARD_IA
aws s3 cp file.tar.gz s3://bucket/key --storage-class GLACIER_IR
```

### Change storage class of existing object
```bash
aws s3api copy-object \
  --bucket my-bucket \
  --key some/key \
  --copy-source my-bucket/some/key \
  --storage-class GLACIER
```

### Common storage classes
| Class | Use Case | Min Storage | Retrieval |
|-------|----------|-------------|-----------|
| STANDARD | Frequent access | None | None |
| STANDARD_IA | Less frequent access | 128KB | None |
| GLACIER_IR | Archive, occasional | 90 days | Milliseconds |
| GLACIER | Archive, rare | 90 days | Minutes-hours |
| DEEP_ARCHIVE | Long-term archive | 180 days | Hours |

## Encryption

### Default encryption (AES-256)
```bash
aws s3api put-bucket-encryption --bucket my-bucket --server-side-encryption-configuration '{
  "Rules": [{
    "ApplyServerSideEncryptionByDefault": {"SSEAlgorithm": "AES256"}
  }]
}'
```

### Use KMS key
```bash
aws s3 cp file.txt s3://bucket/key --sse aws:kms --sse-kms-key-id KEY_ID
```

## Public Access

### Block all public access
```bash
aws s3api put-public-access-block --bucket my-bucket --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
```

### Check current public access settings
```bash
aws s3api get-public-access-block --bucket my-bucket
```

## Tags

### Tag an object
```bash
aws s3api put-object-tagging --bucket my-bucket --key some/key \
  --tagging 'TagSet=[{Key=Project,Value=Website},{Key=Env,Value=Prod}]'
```

### List object tags
```bash
aws s3api get-object-tagging --bucket my-bucket --key some/key
```

## Website Hosting

### Enable static website hosting
```bash
aws s3 website s3://my-bucket --index-document index.html --error-document error.html
```

## Cross-Region Replication

### Enable replication (requires versioning on both buckets)
```bash
# First, create IAM role with replication permissions
# Then:
aws s3api put-bucket-replication --bucket source-bucket --replication-configuration '{
  "Role": "arn:aws:iam::ACCOUNT:role/s3-replication",
  "Rules": [{
    "Status": "Enabled",
    "Priority": 1,
    "Filter": {},
    "Destination": {"Bucket": "arn:aws:s3:::dest-bucket"}
  }]
}'
```