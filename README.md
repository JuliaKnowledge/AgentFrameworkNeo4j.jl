# AgentFrameworkNeo4j.jl

Neo4j knowledge-graph integration for
[AgentFramework.jl](https://github.com/JuliaKnowledge/AgentFramework.jl).

Provides an HTTP-transport Cypher client, a small GraphRAG-style
helper layer (entities, relationships, bi-temporal expiration), and a
drop-in `Neo4jContextProvider` that injects k-hop neighbourhood context
into agent conversations.

```julia
using AgentFramework, AgentFrameworkNeo4j

client = Neo4jClient(
    base_url = "http://localhost:7474",
    user     = "neo4j",
    password = ENV["NEO4J_PASSWORD"],
)

# Upsert an anchor node per user.
add_entity!(client, Neo4jEntity(
    uuid = "user-42", label = "User", name = "Alice",
))

provider = Neo4jContextProvider(
    client       = client,
    seed_uuid_fn = session -> session.user_id,   # or a lookup
    depth        = 2,
    limit        = 10,
)

agent = Agent(
    chat_client       = my_chat_client,
    context_providers = [provider],
)
```

## Surface overview

| Area | Symbols |
|------|---------|
| Transport | `Neo4jClient`, `cypher_query`, `cypher_write`, `ping` |
| Graph ops | `Neo4jEntity`, `Neo4jRelationship`, `add_entity!`, `add_relationship!`, `find_entities`, `find_related`, `expire_relationships!`, `clear_entities!` |
| Context   | `Neo4jContextProvider` |
| Errors    | `Neo4jError` |

The client speaks the Neo4j transactional HTTP API
(`POST /db/{database}/tx/commit`) with either HTTP Basic or Bearer
authentication. A `request_runner` keyword argument is exposed on the
client so tests can swap in a capturing mock — see `test/runtests.jl`
for examples.

Labels and relationship types passed into helpers are validated
against `^[A-Za-z_][A-Za-z0-9_]*$` before being interpolated into
Cypher, so user-supplied strings can't forge statement fragments.

## Bi-temporal edges

`Neo4jRelationship` carries `valid_at` (defaults to `now(UTC)`) and an
optional `expired_at`. `find_related` drops expired edges by default,
matching the "live view" semantics used by knowledge-graph systems like
graphiti. Use `expire_relationships!` to invalidate edges in bulk.

## License

MIT — © 2026 Simon Frost.
