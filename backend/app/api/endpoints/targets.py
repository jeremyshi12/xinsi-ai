from typing import List
from fastapi import APIRouter
from app.schemas.target import TargetDetail, GreenRedFlags

router = APIRouter()

@router.get("/targets", response_model=List[TargetDetail])
async def get_targets():
    return [
        TargetDetail(
            nickname="Jessica",
            avatar_url="https://example.com/jessica.jpg",
            job="Designer",
            age=24,
            city="Shanghai",
            vibe_score=85,
            phase="Crush",
            interest_level_history=[60, 65, 70, 85],
            traits=["Creative", "Funny", "Artistic"],
            flags=GreenRedFlags(
                green_flags=["Replies fast", "Uses emojis"],
                red_flags=[]
            )
        ),
        TargetDetail(
            nickname="Agent Sarah",
            avatar_url="https://example.com/sarah.jpg",
            job="Model",
            age=22,
            city="Beijing",
            vibe_score=92,
            phase="Dating",
            interest_level_history=[50, 80, 85, 92],
            traits=["Elegant", "Smart", "Mysterious"],
            flags=GreenRedFlags(
                green_flags=["Initiates conversation"],
                red_flags=["Busy on weekends"]
            )
        ),
        TargetDetail(
            nickname="Target 03",
            avatar_url="https://example.com/t03.jpg",
            job="Student",
            age=20,
            city="Chengdu",
            vibe_score=60,
            phase="Talking",
            interest_level_history=[40, 50, 55, 60],
            traits=["Energetic", "Talkative"],
            flags=GreenRedFlags(
                green_flags=["Likes your posts"],
                red_flags=["Short replies sometimes"]
            )
        )
    ]
