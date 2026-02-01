from typing import Optional
from pydantic import BaseModel

class Message(BaseModel):
    id: str
    role: str  # user, target, system
    content: str
    analysis: Optional[str] = None
