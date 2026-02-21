# Prism Test

API contract tests using [Stoplight Prism](https://stoplight.io/open-source/prism).

## Files

- `openapi.yaml` — OpenAPI 3.0 specification for the test API
- `test.sh` — Contract test runner script
- `package.json` — Node.js dev dependencies

## Usage

Install dependencies:

```bash
npm install
```

Run mock server only:

```bash
npm run mock
```

Run contract tests (starts mock server, runs tests, stops server):

```bash
npm test
```

## Tests

| Endpoint | Method | Expected Status |
|---|---|---|
| `/users` | GET | 200 |
| `/users` | POST (valid body) | 201 |
| `/users` | POST (missing field) | 400 |
| `/users/{id}` | GET | 200 |
