import importlib.util
import sys
from pathlib import Path

_SPEC = importlib.util.spec_from_file_location("check_repo_hygiene", Path(__file__).with_name("check_repo_hygiene.py"))
assert _SPEC is not None and _SPEC.loader is not None
guard = importlib.util.module_from_spec(_SPEC)
sys.modules[_SPEC.name] = guard
_SPEC.loader.exec_module(guard)
_offending = guard._offending


def test_env_example_templates_are_not_treated_as_secrets() -> None:
    assert _offending([".env.example", "frontend/.env.production.example"]) == []
    assert _offending(["backend/.env.example", "deploy/docker/.env.example"]) == []


def test_non_example_env_files_are_still_rejected() -> None:
    assert _offending(["frontend/.env.production"]) == ["frontend/.env.production"]
