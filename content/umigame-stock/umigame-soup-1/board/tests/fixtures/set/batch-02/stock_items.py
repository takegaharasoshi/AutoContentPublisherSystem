"""Representative authored items for the bridge fixtures."""

from __future__ import annotations


def story(no: str, content_key: str, title: str) -> dict:
    return {
        "no": no,
        "content_key": content_key,
        "title": title,
        "puzzle_type": "story",
        "difficulty": 3,
        "core": "やまびこを通じて合図が伝わった。",
        "problem_text": "男は誰もいない山で返事を待った。なぜ？",
        "truth": "返事は声の反響だった。",
        "fact_sheet": ["男と相手は同じ山にいた。"],
        "expected_questions": [{"q": "山ですか？", "a": "はい"}],
        "hook": "誰もいない山の声",
        "play_example": [{"role": "questioner", "text": "音ですか？"}, {"role": "master", "text": "はい！"}],
        "core_points": ["返事は音の反響"],
        "reveal_text": "声は山に反響した。",
        "judge_criteria": {"points": [{"hit": "声の反響を言い当てた", "touch": "音に触れた"}], "errors": ["別の山"]},
        "core_words": {"words": ["こだま", "反響"], "except": ["小玉"]},
        "caption": "問題文\n#ウミガメのスープ",
        "narration": {"problem": "誰もいない山です。", "rule": "コメントしてね。"},
        "source_note": "素材のメモ",
        "illustration_prompt": "A mountain",
        "rule_text": "遊び方",
        "character_lines": {"master": {"intro": "質問してみて！"}},
    }


ITEMS = [
    story("U29", "017-distant-call", "山からの返事"),
    story("U31", "019-cold-window", "冬の窓"),
    story("U32", "020-unbuilt", "未ビルドの問題"),
]
