# Simple Drive

A Ruby on Rails API for storing and retrieving blobs using multiple interchangeable storage backends.

## Features

- Store and retrieve Base64-encoded binary data.
- Unique blob identifiers.
- Three storage backends:
  - Local filesystem
  - PostgreSQL database
  - Amazon S3
- Bearer token authentication.
- Automated integration tests.

## Requirements

- Ruby 3.3+
- Rails 8.1+
- PostgreSQL
- An AWS S3 bucket and IAM credentials (for S3 storage)

## Installation

Clone the repository:

```bash
git clone https://github.com/abdullahmutabagani/simple_drive.git
cd simple_drive
```

Install dependencies:

```bash
bundle install
```

Create and migrate the database:

```bash
bin/rails db:create
bin/rails db:migrate
```

## Configuration

Configure the following environment variables:

| Variable | Description |
|---|---|
| `API_BEARER_TOKEN` | API authentication token |
| `STORAGE_BACKEND` | Storage backend: `local`, `database`, or `s3` |
| `LOCAL_STORAGE_PATH` | Local storage directory (optional; defaults to `storage/blobs`) |
| `AWS_ACCESS_KEY_ID` | AWS access key (S3 only) |
| `AWS_SECRET_ACCESS_KEY` | AWS secret key (S3 only) |
| `AWS_REGION` | AWS region (S3 only) |
| `S3_BUCKET` | S3 bucket name (S3 only) |

Never commit AWS credentials or real authentication tokens to the repository.

## Running the application

Set your authentication token:

```bash
export API_BEARER_TOKEN="your-secret-token"
```

Select a storage backend:

```bash
export STORAGE_BACKEND="local"
```

For local storage, optionally configure the storage directory:

```bash
export LOCAL_STORAGE_PATH="/your/storage/directory"
```

Start the Rails server:

```bash
bin/rails server
```

### Selecting a storage backend

Set `STORAGE_BACKEND` to one of the following:

- `local` — stores files in the configured local storage directory.
- `database` — stores binary data in a separate PostgreSQL table.
- `s3` — stores files in Amazon S3 using HTTP requests and AWS Signature Version 4.

For S3, configure all four AWS environment variables before starting the server.

## API

All requests require Bearer token authentication:

```http
Authorization: Bearer your-secret-token
```

### Create a blob

**POST** `/v1/blobs`

Request:

```json
{
  "id": "example_001",
  "data": "SGVsbG8gU2ltcGxlIFN0b3JhZ2UgV29ybGQh"
}
```

Example:

```bash
curl -X POST http://localhost:3000/v1/blobs \
  -H "Authorization: Bearer your-secret-token" \
  -H "Content-Type: application/json" \
  -d '{"id":"example_001","data":"SGVsbG8gU2ltcGxlIFN0b3JhZ2UgV29ybGQh"}'
```

### Retrieve a blob

**GET** `/v1/blobs/:id`

Example:

```bash
curl http://localhost:3000/v1/blobs/example_001 \
  -H "Authorization: Bearer your-secret-token"
```

Response:

```json
{
  "id": "example_001",
  "data": "SGVsbG8gU2ltcGxlIFN0b3JhZ2UgV29ybGQh",
  "size": 27,
  "created_at": "2026-12-15T00:00:00Z"
}
```

The `size` field represents the data size in bytes, and `created_at` is returned in UTC.

## Error responses

| HTTP status | Description |
|---|---|
| 400 | Missing fields or invalid Base64 data |
| 401 | Unauthorized |
| 404 | Blob not found |
| 409 | Blob ID already exists |
| 500 | Internal server error |

## Running tests

Run the complete test suite:

```bash
bin/rails test
```

Test individual storage backends:

```bash
STORAGE_BACKEND=local bin/rails test
STORAGE_BACKEND=database bin/rails test
STORAGE_BACKEND=s3 bin/rails test
```

## Architecture

The application separates blob metadata from the actual binary data.

- `Blob` tracks the blob ID, storage backend, size, and timestamps.
- `StoredObject` stores binary data when the database backend is selected.
- Storage adapters provide a common interface for storing and retrieving data.
- `StorageFactory` selects the configured backend.

## Technologies

- Ruby on Rails
- PostgreSQL
- Amazon S3
- HTTP and AWS Signature Version 4
- Minitest