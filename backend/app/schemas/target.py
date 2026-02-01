from typing import List, Optional
from pydantic import BaseModel

class GreenRedFlags(BaseModel):
    green_flags: List[str] = []
    red_flags: List[str] = []

class TargetBase(BaseModel):
    nickname: str
    avatar_url: Optional[str] = None
    job: Optional[str] = None
    age: Optional[int] = None
    city: Optional[str] = None

class TargetDetail(TargetBase):
    vibe_score: int
    phase: str
    interest_level_history: List[int]
    traits: List[str]
    flags: Optional[GreenRedFlags] = None
