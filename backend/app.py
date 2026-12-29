"""Local-development API for the Orbit AI mobile application."""

import json
import os
from collections.abc import Callable
from typing import Literal
from urllib.request import Request, urlopen

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field, field_validator


class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=4000)

    @field_validator("message")
    @classmethod
    def validate_message(cls, value: str) -> str:
        value = value.strip()
        if not value:
            raise ValueError("Message must not be blank")
        return value


class ChatReply(BaseModel):
    reply: str
    mode: Literal["demo", "live"]


def configured_reply(message: str) -> ChatReply:
    key = os.environ.get("ORBIT_API_KEY")
    if not key:
        return ChatReply(
            reply=(
                "Demo mode: your message reached the Orbit backend successfully. "
                "Configure a server-side model to enable generated responses."
            ),
            mode="demo",
        )
    model = os.environ.get("ORBIT_MODEL")
    if not model:
        raise RuntimeError("Model configuration missing")
    payload = json.dumps(
        {"model": model, "messages": [{"role": "user", "content": message}]}
    ).encode()
    request = Request(
        "https://api.openai.com/v1/chat/completions",
        data=payload,
        headers={
            "Authorization": f"Bearer {key}",
            "Content-Type": "application/json",
        },
        method="POST",
    )
    with urlopen(request, timeout=30) as response:
        data = json.load(response)
    content = data["choices"][0]["message"]["content"]
    if not isinstance(content, str) or not content.strip():
        raise RuntimeError("Empty model response")
    return ChatReply(reply=content, mode="live")


def create_app(
    responder: Callable[[str], ChatReply] | None = None,
) -> FastAPI:
    app = FastAPI(title="Orbit AI", version="0.1.0")
    respond = responder or configured_reply

    @app.get("/health")
    def health() -> dict[str, str]:
        return {"status": "ok"}

    @app.post("/v1/chat", response_model=ChatReply)
    def chat(request: ChatRequest) -> ChatReply:
        try:
            return respond(request.message)
        except Exception as exc:
            raise HTTPException(502, "AI service unavailable. Please retry.") from exc

    return app


app = create_app()
