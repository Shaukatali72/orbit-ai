# Orbit AI initial integration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox syntax for tracking.

**Goal:** Deliver an independently runnable initial Flutter-to-FastAPI chat integration.

**Architecture:** A feature-scoped Riverpod controller reads a repository interface; an HTTP implementation converts typed chat DTOs. FastAPI accepts a validated message, invokes a configured responder, and returns a typed reply with mode metadata.

**Tech Stack:** Flutter 3.47.8, Dart 3.13.7, Riverpod, FastAPI, Python.

**Spec:** docs/superpowers/specs/2026-12-29-orbit-ai-design.md

## Global Constraints
- No corporate source, secrets, assets or credentials.
- Initial slice is local development only; demo mode labelled; no fake claim of live AI.
- Android/iOS targets, feature-first architecture, package imports, async lifecycle guardrails.

## Review Focus
- Whitespace requests and oversize payloads rejected by API.
- Blank input cannot send; pending send cannot duplicate.
- Reply mode visibly distinguishes demo from live.
- Network failure shown and composer remains usable.
- Provider/model failure returns safe error, not sensitive response detail.

## Task 1: Backend chat contract
Files: backend/app.py, backend/tests/test_api.py, backend/requirements.txt
- [ ] Write tests for GET /health, POST /v1/chat valid demo reply, whitespace and oversized message rejection, provider exception.
- [ ] Run test suite; missing endpoint/implementation must fail.
- [ ] Implement create_app(responder=None), typed ChatRequest(message) and ChatReply(reply, mode), injected responder and environment-configured live API.
- [ ] Run python -m pytest -q backend/tests from repo root; must pass.
## Task 2: Flutter integration
Files: lib/config/app_theme.dart, lib/features/chat/models/chat_message.dart, repository/chat_repository.dart, controllers/chat_controller.dart, views/chat_page.dart, lib/features/home/views/home_page.dart, lib/main.dart, test/widget_test.dart.
- [ ] Write widget tests for home navigation, sending a message and showing reply, blank input and failure; override repo with deterministic fake.
- [ ] Run flutter test; tests fail until implementation.
- [ ] Implement ChatRepository.send(String) returning ChatReply, ChatController state, responsive home and chat with accessible UI and retryable errors.
- [ ] Run dart format, flutter analyze, flutter test; all pass.
## Task 3: Documentation and verification
- [ ] Document setup and unsupported features; add CI for Python and Flutter; ensure secret ignore and environment config.
- [ ] Repeat backend tests, Flutter tests and analyzer; build if supported locally. No push without remote access.
