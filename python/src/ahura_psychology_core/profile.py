"""Validation and safe export helpers for Ahura's current Flutter profile format."""

from __future__ import annotations

from datetime import datetime, timezone
from typing import Any

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

ALLOWED_PROFILE_FIELDS = frozenset(
    {
        "fullName",
        "birthDate",
        "gender",
        "maritalStatus",
        "education",
        "occupation",
        "city",
        "familyStructure",
        "livingSituation",
        "importantRelationships",
        "supportNetwork",
        "interests",
        "selfDescription",
        "strengths",
        "concerns",
        "previousSupport",
        "goals",
        "preferredSupport",
        "personalNotes",
    }
)
PRIVATE_PROFILE_FIELDS = frozenset({"personalNotes"})


def _require_timezone(value: datetime) -> datetime:
    if value.tzinfo is None or value.utcoffset() is None:
        raise ValueError("timestamp must include a timezone")
    return value


class StrictModel(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)


class MoodEntry(StrictModel):
    id: str = Field(min_length=1, max_length=128)
    mood: str = Field(min_length=1, max_length=80)
    created_at: datetime = Field(validation_alias="createdAt", serialization_alias="createdAt")
    note: str = Field(default="", max_length=1000)

    @field_validator("created_at")
    @classmethod
    def timestamp_must_be_aware(cls, value: datetime) -> datetime:
        return _require_timezone(value)


class FlutterProfileRecord(StrictModel):
    schema_version: int = Field(validation_alias="schemaVersion", serialization_alias="schemaVersion")
    values: dict[str, str]
    created_at: datetime = Field(validation_alias="createdAt", serialization_alias="createdAt")
    updated_at: datetime = Field(validation_alias="updatedAt", serialization_alias="updatedAt")
    mood_entries: list[MoodEntry] = Field(
        default_factory=list,
        validation_alias="moodEntries",
        serialization_alias="moodEntries",
        max_length=1000,
    )

    @field_validator("schema_version")
    @classmethod
    def supported_schema_only(cls, value: int) -> int:
        if value != 1:
            raise ValueError("unsupported profile schema version")
        return value

    @field_validator("created_at", "updated_at")
    @classmethod
    def timestamps_must_be_aware(cls, value: datetime) -> datetime:
        return _require_timezone(value)

    @field_validator("values")
    @classmethod
    def validate_profile_fields(cls, values: dict[str, str]) -> dict[str, str]:
        unknown = set(values) - ALLOWED_PROFILE_FIELDS
        if unknown:
            raise ValueError(f"unsupported profile fields: {', '.join(sorted(unknown))}")
        if any(len(value) > 3000 for value in values.values()):
            raise ValueError("profile field exceeds 3000 characters")
        return values

    @model_validator(mode="after")
    def updated_not_before_created(self) -> "FlutterProfileRecord":
        if self.updated_at < self.created_at:
            raise ValueError("updatedAt cannot be earlier than createdAt")
        return self


def validate_flutter_profile(payload: dict[str, Any]) -> FlutterProfileRecord:
    """Validate a JSON-compatible record exported from the current Flutter profile store."""
    return FlutterProfileRecord.model_validate(payload)


def prepare_share_export(
    record: FlutterProfileRecord, *, include_private_notes: bool = False
) -> dict[str, Any]:
    """Return a JSON-compatible export; private free-text notes are excluded by default."""
    values = dict(record.values)
    if not include_private_notes:
        values = {key: value for key, value in values.items() if key not in PRIVATE_PROFILE_FIELDS}

    moods = []
    for entry in record.mood_entries:
        item = entry.model_dump(mode="json", by_alias=True)
        if not include_private_notes:
            item["note"] = ""
        moods.append(item)

    return {
        "schemaVersion": record.schema_version,
        "values": values,
        "createdAt": record.created_at.astimezone(timezone.utc).isoformat(),
        "updatedAt": record.updated_at.astimezone(timezone.utc).isoformat(),
        "moodEntries": moods,
        "exportNotice": (
            "User-provided information only. This document is not a clinical diagnosis "
            "or a substitute for professional assessment."
        ),
    }
