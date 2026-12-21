#!/usr/bin/env python3
"""Tests for v1.16.0: verify-deploy, archive, audit-hooks."""

import subprocess
import tempfile
from pathlib import Path

import pytest

WFCTL = Path(__file__).parents[1] / "skills" / "grill-then-implement" / "scripts" / "wfctl.sh"


def test_help_shows_new_commands():
    """help shows verify-deploy, archive, audit-hooks."""
    result = subprocess.run(
        ["bash", str(WFCTL), "help"],
        capture_output=True,
        text=True,
        encoding='utf-8',
        errors='ignore',
    )
    assert result.returncode == 0
    assert "verify-deploy" in result.stdout
    assert "archive" in result.stdout
    assert "audit-hooks" in result.stdout


def test_archive_missing_task_dir():
    """archive fails when task directory doesn't exist."""
    with tempfile.TemporaryDirectory() as tmp:
        repo = Path(tmp)
        result = subprocess.run(
            ["bash", str(WFCTL), "archive", str(repo), "test-slug"],
            capture_output=True,
            text=True,
            encoding='utf-8',
            errors='ignore',
            cwd=repo,
        )
        assert result.returncode != 0


def test_archive_success():
    """archive copies task directory to docs/tasks/."""
    with tempfile.TemporaryDirectory() as tmp:
        repo = Path(tmp)
        task_dir = repo / ".agents" / "tasks" / "test-slug"
        task_dir.mkdir(parents=True)
        (task_dir / "SPEC.md").write_text("# SPEC")
        (task_dir / "brief.md").write_text("# brief")
        
        result = subprocess.run(
            ["bash", str(WFCTL), "archive", str(repo), "test-slug"],
            capture_output=True,
            text=True,
            encoding='utf-8',
            errors='ignore',
            cwd=repo,
        )
        assert result.returncode == 0
        
        # Check archive created
        archive_dir = repo / "docs" / "tasks" / "test-slug"
        assert archive_dir.exists()
        assert (archive_dir / "SPEC.md").exists()
        assert (archive_dir / "brief.md").exists()


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
