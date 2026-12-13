from email import message

import boto3

from bedrock.config import AWS_REGION, BEDROCK_MODEL_ID

class BedrockClient:
    def __init__(self):
        self.client = boto3.client(
            "bedrock-runtime",
            region_name=AWS_REGION,
        )

    def generate(self, prompt: str) -> str:
        response = self.client.converse(
            modelId = BEDROCK_MODEL_ID,
            system=[
                {
                    "text": """
                    You are a senior Python developer.

                    Instructions:
                    - Explain concepts in simple language.
                    - Provide Python examples.
                    - Prefer clean and maintainable code.
                    - If you don't know something, say so.
                    """
                }
            ],
            messages=[
                {
                    "role": "user",
                    "content": [{"text": prompt}]
                }
            ],
            inferenceConfig={
                "maxTokens": 512,
                "temperature": 0.5,
                "topP": 0.9,
            }
        )

        return response["output"]["message"]["content"][0]["text"]