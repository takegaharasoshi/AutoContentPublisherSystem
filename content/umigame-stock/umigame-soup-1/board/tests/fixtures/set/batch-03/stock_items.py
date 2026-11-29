"""A stock item in a later batch."""

from __future__ import annotations


ITEMS = [{
    "no": "U30",
    "content_key": "018-empty-cup",
    "title": "満杯のカップ",
    "puzzle_type": "misdirection",
    "difficulty": 2,
    "core": "カップという名前の犬の話だ。",
    "problem_text": "彼はカップに水を入れずに、満杯だと言った。なぜ？",
    "truth": "カップは犬の名前だった。",
    "fact_sheet": ["カップは固有名詞。"],
    "expected_questions": [{"q": "容器ですか？", "a": "いいえ"}],
    "hook": "何も入らないカップ",
    "play_example": [{"role": "master", "text": "いいえ。"}],
    "core_points": ["固有名詞"],
    "reveal_text": "カップは犬の名前。",
    "judge_criteria": {"points": [{"hit": "名前", "touch": "言葉の意味"}], "errors": []},
    "core_words": {"words": ["イヌ"], "except": []},
    "caption": "短いキャプション",
    "narration": {"problem": "満杯のカップです。", "rule": "コメントしてね。"},
}]
