# Projects: status board

Agents: update your project's row when you finish a unit of work (rule 4 in `AGENTS.md`).

| Project | Folder | Repo | What it is | Stage | Next step |
|---|---|---|---|---|---|
| Crypto Exchange | `crypto-exchange/` | [github](https://github.com/yusufunlu/crypto-exchange) | Two-service mini exchange: off-chain matching + Ethereum Sepolia settlement via Kafka (Java 21, Spring Boot 3.5, Web3j, Postgres) | Working | Add Testcontainers tests + Flyway; fix absolute paths in .claude skill/agent |
| Blog + AI Chatbot | `blog/` | [github](https://github.com/yusufunlu/blog) · [site](https://yusufunlu.github.io/blog) | Gatsby blog with a recruiter chatbot (Cloudflare Worker → Claude Haiku, layered usage caps) | Live | Streaming / Turnstile ideas from the post; refresh chatbot context |
| Go TinyClient | `go-tinyclient/` | [github](https://github.com/yusufunlu/Go-TinyClient) | Small HTTP client library in Go (2021, Form3 accountapi tests) | Done (older) | Optional modernization (Go version, deps, secure TLS default) |
| Go Stablecoin Ledger | `go-stablecoin-ledger/` | (not created) | Double-entry ledger in Go (gRPC, Postgres, Kafka outbox) with Sepolia ERC-20 reconciliation | Planned | Create repo + AGENTS.md, first transfer endpoint |
| LLM Gateway | `llm-gateway/` | (not created) | Multi-provider LLM gateway: routing, fallback, cost tracking, evals | Planned | After the ledger |
| Career agent | `career/` | private | AI job-search agent (personal data, never public) | Active | Move into hub; convert tool memory into AGENTS.md |
