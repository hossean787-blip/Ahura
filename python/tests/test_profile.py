from datetime import datetime, timezone
import json
from pathlib import Path

import pytest
from pydantic import ValidationError

from ahura_psychology_core import prepare_share_export, validate_flutter_profile


def valid_payload():
    return {
        "schemaVersion": 1,
        "values": {
            "fullName": "آزمایشی",
            "personalNotes": "یادداشت خصوصی",
            "concerns": "نمونه",
        },
        "createdAt": "2026-01-01T10:00:00+00:00",
        "updatedAt": "2026-01-02T10:00:00+00:00",
        "moodEntries": [
            {
                "id": "mood-1",
                "mood": "خوب",
                "createdAt": "2026-01-02T09:00:00+00:00",
                "note": "جزئیات خصوصی",
            }
        ],
    }


def test_accepts_current_flutter_profile_shape():
    record = validate_flutter_profile(valid_payload())
    assert record.values["fullName"] == "آزمایشی"
    assert len(record.mood_entries) == 1


def test_rejects_unknown_profile_fields():
    payload = valid_payload()
    payload["values"]["unknownKey"] = "value"
    with pytest.raises(ValidationError):
        validate_flutter_profile(payload)


def test_rejects_oversized_profile_values():
    payload = valid_payload()
    payload["values"]["concerns"] = "x" * 3001
    with pytest.raises(ValidationError):
        validate_flutter_profile(payload)


def test_rejects_naive_timestamps():
    payload = valid_payload()
    payload["createdAt"] = "2026-01-01T10:00:00"
    with pytest.raises(ValidationError):
        validate_flutter_profile(payload)


def test_share_export_excludes_private_notes_by_default():
    result = prepare_share_export(validate_flutter_profile(valid_payload()))
    assert "personalNotes" not in result["values"]
    assert result["moodEntries"][0]["note"] == ""


def test_share_export_can_include_notes_only_when_explicit():
    result = prepare_share_export(
        validate_flutter_profile(valid_payload()), include_private_notes=True
    )
    assert result["values"]["personalNotes"] == "یادداشت خصوصی"
    assert result["moodEntries"][0]["note"] == "جزئیات خصوصی"


def test_rejects_updated_time_before_created_time():
    payload = valid_payload()
    payload["updatedAt"] = "2025-12-31T10:00:00+00:00"
    with pytest.raises(ValidationError):
        validate_flutter_profile(payload)


def test_requires_flutter_mood_entries_and_mood_notes():
    payload = valid_payload()
    del payload["moodEntries"][0]["note"]
    with pytest.raises(ValidationError):
        validate_flutter_profile(payload)

    payload = valid_payload()
    del payload["moodEntries"]
    with pytest.raises(ValidationError):
        validate_flutter_profile(payload)


def test_rejects_boolean_schema_version():
    payload = valid_payload()
    payload["schemaVersion"] = True
    with pytest.raises(ValidationError):
        validate_flutter_profile(payload)


def test_shared_flutter_fixture_matches_real_profile_contract():
    fixture_path = Path(__file__).parents[2] / "test" / "fixtures" / "flutter_profile_v1.json"
    payload = json.loads(fixture_path.read_text(encoding="utf-8"))
    record = validate_flutter_profile(payload)
    assert record.values["fullName"] == "کاربر آزمایشی"
    assert record.mood_entries[0].note == "یادداشت خصوصی حال روزانه"
