import base64
import os
from groq import Groq
from pydantic import BaseModel
from typing import Literal
import json

class FoodItems(BaseModel):
    items: list[str]
# Function to encode the image
def encode_image(image_path):
  with open(image_path, "rb") as image_file:
    return base64.b64encode(image_file.read()).decode('utf-8')
GROQ_API_KEY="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"

def get_items(image_path):
    base64_image = encode_image(image_path)
    client = Groq(api_key=GROQ_API_KEY)

    chat_completion = client.chat.completions.create(
        messages=[
            {
                "role": "user",
                "content": [
                    {"type": "text", "text": "Give me a list containing only names of food items in the image?"},
                    {
                        "type": "image_url",
                        "image_url": {
                            "url": f"data:image/jpeg;base64,{base64_image}",
                        },
                    },
                ],
            }
        ],
        response_format={
            "type": "json_schema",
            "json_schema": {
                "name": "food_items",
                "schema": FoodItems.model_json_schema()
            }
        },
        model="meta-llama/llama-4-scout-17b-16e-instruct",
    )

    review = FoodItems.model_validate(json.loads(chat_completion.choices[0].message.content))
    return review.items




