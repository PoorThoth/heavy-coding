#!/usr/bin/env python3
"""Tests for v1.16.0: verify-deploy, archive, audit-hooks."""

import os
import subprocess
import sys
from pathlib import Path

import pytest

WFCTL = Path(__file__).parents[1] / "skills" / "grill-then-implement" / "scripts" / "wfctl.sh"


def test_verify_deploy_help():
    """verify-deploy command exists and shows help."""
    result = subprocess.run(
        ["bash", str(WFCTL), "help"],
        capture_output=True,
        text=True,
        encoding='utf-8',
        errors='ignore',
    )
    assert result.returncode == 0
    assert "verify-deploy" in result.stdout


def test_archive_help():
    """archive command exists and shows help."""
    result = subprocess.run(
        ["bash", str(WFCTL), "help"],
        capture_output=True,
        text=True,
        encoding='utf-8',
        errors='ignore',
    )
    assert result.returncode == 0
    assert "archive" in result.stdout


def test_audit_hooks_help():
    """audit-hooks command exists and shows help."""
    result = subprocess.run(
        ["bash", str(WFCTL), "help"],
        capture_output=True,
        text=True,
        encoding='utf-8',
        errors='ignore',
    )
    assert result.returncode == 0
    assert "audit-hooks" in result.stdout


def test_archive_missing_directory():
    """archive fails when directory doesn't exist."""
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
