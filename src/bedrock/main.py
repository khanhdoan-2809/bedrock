from bedrock_client import BedrockClient

bedrock = BedrockClient()

answer = bedrock.generate(
    "Explain semantic search."
)

print(answer)