"""Every committed finding must match the shared schema and be marked sanitized."""
import json
from pathlib import Path

import pytest
from jsonschema import Draft202012Validator, FormatChecker

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = json.loads((ROOT / "schema" / "finding.schema.json").read_text())
VALIDATOR = Draft202012Validator(SCHEMA, format_checker=FormatChecker())

VALID = sorted((ROOT / "schema" / "examples").glob("*.json"))
INVALID = sorted((ROOT / "schema" / "invalid").glob("*.json"))


def test_schema_is_valid():
    Draft202012Validator.check_schema(SCHEMA)


@pytest.mark.parametrize("path", VALID, ids=lambda p: p.name)
def test_valid_examples_pass(path):
    finding = json.loads(path.read_text())
    errors = sorted(VALIDATOR.iter_errors(finding), key=str)
    assert not errors, "\n".join(e.message for e in errors)
    assert finding["sanitized"] is True


@pytest.mark.parametrize("path", INVALID, ids=lambda p: p.name)
def test_invalid_examples_fail(path):
    finding = json.loads(path.read_text())
    assert list(VALIDATOR.iter_errors(finding)), f"{path.name} should have failed validation"
