from bedrock.bedrock_client import BedrockClient


def main() -> None:
    bedrock = BedrockClient()

    answer = bedrock.generate(
        "Explain semantic search."
    )

    print(answer)


if __name__ == "__main__":
    main()
