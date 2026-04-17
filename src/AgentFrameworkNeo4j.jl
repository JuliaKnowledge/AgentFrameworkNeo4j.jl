module AgentFrameworkNeo4j

using AgentFramework
using Base64: base64encode
using Dates
using HTTP
using JSON3

import AgentFramework:
    after_run!,
    before_run!,
    extend_messages!,
    AgentSession,
    BaseContextProvider,
    Message,
    SessionContext,
    ROLE_USER,
    ROLE_ASSISTANT,
    ROLE_SYSTEM

include("exceptions.jl")
include("client.jl")
include("cypher.jl")
include("graph_ops.jl")
include("context_provider.jl")

export Neo4jError
export Neo4jClient, cypher_query, cypher_write, ping
export Neo4jEntity, Neo4jRelationship
export add_entity!, add_relationship!, find_entities, find_related
export expire_relationships!, clear_entities!
export Neo4jContextProvider

end # module AgentFrameworkNeo4j
