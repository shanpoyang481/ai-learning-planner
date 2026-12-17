"""Compatibility imports; the source of truth is learning_plan.services.prompt_builder."""

from learning_plan.services.prompt_builder import (
    OUTPUT_SCHEMA,
    SYSTEM_PROMPT,
    build_messages,
    build_user_prompt,
    format_curriculum,
    format_student,
)

__all__ = [
    "OUTPUT_SCHEMA",
    "SYSTEM_PROMPT",
    "build_messages",
    "build_user_prompt",
    "format_curriculum",
    "format_student",
]
